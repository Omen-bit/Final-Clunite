#!/usr/bin/env python3
"""
Demo dataset for the DSSA club at DKTE (analytics + student ranking).

Everything here is SYNTHETIC and tagged so it can be found and removed:
  * users:   email ends with @demo.clunite.invalid, bio starts "Demo profile"
  * events:  contact_info.demo = true
  * certs:   template_config.demo = true
Real rows are never modified, except clubs.members_count / events_hosted_count
of the DSSA club, which are recomputed.

Usage (run from the repo root; reads .env.local, never prints keys):
  python scripts/demo-data/dssa_demo.py plan     # build + print a summary, no writes
  python scripts/demo-data/dssa_demo.py apply    # insert (idempotent: fixed IDs)
  python scripts/demo-data/dssa_demo.py remove   # delete everything tagged above
"""
import json, random, sys, uuid, urllib.request, urllib.error
from datetime import datetime, timedelta, timezone

ROOT = '.'
DSSA_ID = 'd0118a43-13ee-42b9-9be7-11e0e409005f'          # existing DSSA club at DKTE
DEMO_DOMAIN = 'demo.clunite.invalid'
NS = uuid.UUID('6f1d1e0a-5d1b-4c52-9a43-0d5e5c0de000')
DKTE = "Dattajirao Kadam Technical Education Society's Textile & Engineering Institute, Ichalkaranji."
rng = random.Random(2026)

# ---------------------------------------------------------------- env / REST
env = {}
for line in open(ROOT + '/.env.local', encoding='utf8'):
    line = line.strip()
    if line and not line.startswith('#') and '=' in line:
        k, v = line.split('=', 1)
        env[k] = v.strip().strip('"').strip("'")
URL, KEY = env['NEXT_PUBLIC_SUPABASE_URL'], env['SUPABASE_SERVICE_ROLE_KEY']


def call(path, method='GET', body=None, prefer=None):
    h = {'apikey': KEY, 'Authorization': 'Bearer ' + KEY, 'Content-Type': 'application/json'}
    if prefer:
        h['Prefer'] = prefer
    req = urllib.request.Request(URL + '/rest/v1/' + path, method=method, headers=h,
                                 data=json.dumps(body).encode() if body is not None else None)
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            raw = r.read().decode()
            return r.status, (json.loads(raw) if raw else None)
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()[:400]


def uid(kind, key):
    return str(uuid.uuid5(NS, f'{kind}:{key}'))


def insert(table, rows, conflict='id'):
    for i in range(0, len(rows), 150):
        st, body = call(f'{table}?on_conflict={conflict}', 'POST', rows[i:i + 150],
                        'resolution=ignore-duplicates,return=minimal')
        if st >= 300:
            raise SystemExit(f'insert into {table} failed ({st}): {body}')


# ---------------------------------------------------------------- people
MALE = ['Aarav', 'Aditya', 'Akash', 'Amey', 'Ankit', 'Atharv', 'Chinmay', 'Dhruv', 'Harsh', 'Ishaan', 'Kunal', 'Mayur',
        'Nikhil', 'Omkar', 'Pratik', 'Rahul', 'Rohan', 'Sagar', 'Sahil', 'Shubham', 'Siddharth', 'Tejas', 'Vedant',
        'Vishal', 'Yash', 'Rushikesh', 'Prathamesh', 'Swapnil', 'Onkar', 'Gaurav']
FEMALE = ['Aditi', 'Ananya', 'Anushka', 'Divya', 'Gayatri', 'Isha', 'Kavya', 'Mrunal', 'Neha', 'Pooja', 'Prachi',
          'Priya', 'Rutuja', 'Sakshi', 'Shreya', 'Sneha', 'Tanvi', 'Trupti', 'Vaishnavi', 'Pranjal', 'Komal',
          'Aishwarya', 'Janhavi', 'Madhura', 'Samruddhi']
SURNAME = ['Patil', 'Jadhav', 'Kulkarni', 'Shinde', 'Pawar', 'More', 'Desai', 'Mane', 'Kadam', 'Chougule', 'Bhosale',
           'Gaikwad', 'Kamble', 'Sawant', 'Deshmukh', 'Joshi', 'Naik', 'Kore', 'Mohite', 'Thorat', 'Salunkhe', 'Nikam',
           'Yadav', 'Shaikh', 'Mulla', 'Jamadar', 'Gurav', 'Khot', 'Kakade', 'Waghmare', 'Powar', 'Magdum', 'Hegade',
           'Dange', 'Mahajan', 'Chavan', 'Sutar', 'Ghatge', 'Bagal', 'Kolekar']

AIDS = 'Artificial Intelligence and Data Science'
DKTE_BRANCH = [(AIDS, 0.46), ('Computer Science and Engineering', 0.24), ('Information Technology', 0.10),
               ('Electronics and Telecommunication Engineering', 0.09), ('Mechanical Engineering', 0.06),
               ('Electrical Engineering', 0.05)]
YEARS = [('1st year', 0.10), ('2nd year', 0.28), ('3rd year', 0.38), ('4th year', 0.24)]
OTHER_COLLEGES = [
    ('Walchand College of Engineering, Sangli', 7),
    ("K. E. Society's Rajarambapu Institute of Technology, Walwa, Sangli", 6),
    ("Kolhapur Institute of Technology's College of Engineering(Autonomous), Kolhapur", 5),
    ('Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', 4),
    ('Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 3),
    ('D.Y. Patil College of Engineering and Technology, Kolhapur', 3),
    ("Bharati Vidyapeeth's College of Engineering, Kolhapur", 2),
]
OTHER_BRANCH = [('Computer Science and Engineering', 0.4), ('Information Technology', 0.2), (AIDS, 0.15),
                ('Electronics and Telecommunication Engineering', 0.15), ('Mechanical Engineering', 0.1)]


def pick(weighted):
    r, acc = rng.random(), 0
    for v, w in weighted:
        acc += w
        if r <= acc:
            return v
    return weighted[-1][0]


_used = set()


def make_students():
    st, existing = call('users?select=full_name')
    taken = {u['full_name'].lower() for u in existing} if st == 200 else set()
    out = []

    def one(i, college, kind):
        while True:
            female = rng.random() < (0.42 if kind == 'dkte' else 0.35)
            first = rng.choice(FEMALE if female else MALE)
            name = f'{first} {rng.choice(SURNAME)}'
            if name.lower() not in taken and name not in _used:
                break
        _used.add(name)
        slug = name.lower().replace(' ', '.')
        return {
            'id': uid('user', f'{kind}-{i}'),
            'email': f'demo.{slug}.{i}@{DEMO_DOMAIN}',
            'full_name': name,
            'role': 'student',
            'college': college,
            'branch': pick(DKTE_BRANCH if kind == 'dkte' else OTHER_BRANCH),
            'year': pick(YEARS),
            'gender': 'female' if female else 'male',
            'bio': 'Demo profile (sample data)',
        }

    for i in range(64):
        s = one(i, DKTE, 'dkte')
        # engagement level drives how often they register / attend
        s['_p'] = 1.0 if i < 3 else 0.92 if i < 8 else 0.62 if i < 26 else 0.30 if i < 52 else 0.10
        out.append(s)
    n = 0
    for college, count in OTHER_COLLEGES:
        for _ in range(count):
            s = one(100 + n, college, 'other')
            s['_p'] = 0.18
            out.append(s)
            n += 1
    return out


# ---------------------------------------------------------------- events
D = lambda s: datetime.fromisoformat(s).replace(tzinfo=timezone(timedelta(hours=5, minutes=30)))
EVENTS = [
    # key, title, type, category, start, end, fee, max, prize, team, cert, mode, venue, tags, level, target, extra_income
    ('py', 'Python Foundations for Data Science', 'workshop', 'Technology', '2025-08-23T10:00', None, 0, 80, None, 'solo', True, 'offline', 'DKTE Seminar Hall', ['python', 'data-science', 'beginner'], 'beginner', 52, 0),
    ('pandas', 'Pandas Power Hour', 'workshop', 'Technology', '2025-09-13T14:00', None, 0, 80, None, 'solo', True, 'offline', 'DKTE Computer Lab 3', ['pandas', 'data-analysis'], 'beginner', 46, 0),
    ('sql', 'SQL Sprint', 'workshop', 'Technology', '2025-10-04T10:00', None, 50, 70, None, 'solo', True, 'offline', 'DKTE Computer Lab 2', ['sql', 'databases'], 'beginner', 49, 0),
    ('kaggle1', 'Kaggle Kickoff: Titanic to Top 10', 'competition', 'Technology', '2025-11-08T10:00', None, 0, 60, 5000, 'solo', True, 'offline', 'DKTE Computer Lab 3', ['kaggle', 'ml', 'competition'], 'intermediate', 41, 8000),
    ('stats', 'Statistics for ML Crash Course', 'workshop', 'Research', '2025-12-13T10:00', None, 100, 60, None, 'solo', True, 'offline', 'DKTE Seminar Hall', ['statistics', 'ml'], 'intermediate', 38, 6000),
    ('pbi', 'Power BI Dashboard Day', 'workshop', 'Technology', '2026-01-24T10:00', None, 100, 70, None, 'solo', True, 'offline', 'DKTE Computer Lab 2', ['power-bi', 'dashboards', 'bi'], 'beginner', 57, 8000),
    ('datathon', 'DataThon 2K26', 'hackathon', 'Technology', '2026-02-21T09:00', '2026-02-22T17:00', 150, 36, 30000, 'group_4+', True, 'offline', 'DKTE Main Auditorium', ['hackathon', 'data-science', 'ml', 'inter-college'], 'intermediate', 28, 45000),
    ('talk', 'Guest Talk: Careers in Data Science', 'seminar', 'Technology', '2026-03-14T11:00', None, 0, 150, None, 'solo', False, 'offline', 'DKTE Main Auditorium', ['careers', 'industry-talk'], 'beginner', 94, 0),
    ('mlf', 'Machine Learning Foundations Series', 'workshop', 'Technology', '2026-04-18T10:00', '2026-04-19T16:00', 200, 60, None, 'solo', True, 'hybrid', 'DKTE Seminar Hall and Online', ['ml', 'scikit-learn'], 'intermediate', 55, 10000),
    ('story', 'Data Storytelling Webinar', 'seminar', 'Technology', '2026-06-20T17:00', None, 0, 200, None, 'solo', False, 'online', 'Online', ['storytelling', 'visualization'], 'beginner', 71, 0),
    ('viz', 'Data Visualization Challenge', 'competition', 'Design', '2026-08-29T10:00', None, 50, 60, 8000, 'solo', True, 'offline', 'DKTE Computer Lab 3', ['visualization', 'tableau', 'competition'], 'intermediate', 44, 12000),
    ('genai', 'Intro to Generative AI', 'workshop', 'Technology', '2026-09-19T10:00', None, 100, 90, None, 'solo', True, 'offline', 'DKTE Seminar Hall', ['genai', 'llm', 'prompting'], 'beginner', 78, 7000),
    ('kaggle2', 'Predict the Price: Kaggle Club Contest', 'competition', 'Technology', '2026-10-17T10:00', None, 0, 40, 10000, 'group_4+', True, 'offline', 'DKTE Computer Lab 3', ['kaggle', 'regression', 'competition'], 'advanced', 30, 15000),
    ('clinic', 'Resume and Data Portfolio Clinic', 'seminar', 'Business', '2026-11-14T11:00', None, 0, 100, None, 'solo', False, 'offline', 'DKTE Seminar Hall', ['careers', 'portfolio'], 'beginner', 66, 0),
    ('sqladv', 'SQL for Analysts: Advanced', 'workshop', 'Technology', '2026-11-28T10:00', None, 100, 70, None, 'solo', True, 'offline', 'DKTE Computer Lab 2', ['sql', 'window-functions', 'analytics'], 'advanced', 58, 6000),
    # ---- upcoming (open for registration) ----
    ('orient', 'Data Science Orientation 2K27', 'seminar', 'Technology', '2026-12-12T11:00', None, 0, 150, None, 'solo', False, 'offline', 'DKTE Main Auditorium', ['orientation', 'data-science', 'freshers'], 'beginner', 64, 0),
    ('winter', 'Python for Analytics: Winter Bootcamp', 'workshop', 'Technology', '2027-01-09T10:00', '2027-01-10T16:00', 150, 60, None, 'solo', True, 'offline', 'DKTE Computer Lab 3', ['python', 'analytics', 'bootcamp'], 'beginner', 40, 0),
    ('cup', 'Kaggle Winter Cup', 'competition', 'Technology', '2027-01-30T10:00', None, 0, 80, 12000, 'group_4+', True, 'offline', 'DKTE Computer Lab 2', ['kaggle', 'competition', 'teams'], 'intermediate', 24, 0),
    ('datathon27', 'DataThon 2K27', 'hackathon', 'Technology', '2027-02-20T09:00', '2027-02-21T17:00', 200, 100, 40000, 'group_4+', True, 'offline', 'DKTE Main Auditorium', ['hackathon', 'inter-college', 'ml'], 'intermediate', 27, 0),
]
NOW = datetime.now(timezone.utc)
# registration closes within about a month so the "time left" on cards stays short
UPCOMING_DEADLINE = {'orient': '2026-12-09T18:00', 'winter': '2026-12-20T18:00', 'cup': '2026-12-22T18:00', 'datathon27': '2026-12-29T18:00'}
TEAM_KEYS = {'datathon', 'kaggle2'}
OUTSIDE_FRIENDLY = {'datathon27': 0.40, 'cup': 0.25, 'datathon': 0.45, 'kaggle2': 0.30, 'viz': 0.2, 'kaggle1': 0.15, 'mlf': 0.12}

DESC = {
    'workshop': 'Hands-on session by the Data Science Student Association with guided exercises and take-home notebooks.',
    'competition': 'Individual and team competition with a public leaderboard, judged on accuracy and clarity of approach.',
    'hackathon': 'Two-day inter-college data hackathon: teams build an analytics or ML solution and present to a judging panel.',
    'seminar': 'Talk and Q&A for students interested in data science careers.',
}


def build():
    students = make_students()
    dkte = [s for s in students if s['college'] == DKTE]
    outside = [s for s in students if s['college'] != DKTE]
    owner = call(f'clubs?select=created_by&id=eq.{DSSA_ID}')[1][0]['created_by']
    core = dkte[:3]                          # demo "core team" (moderators)
    events, regs, certs, expenses = [], [], [], []
    xp_events = {}

    for idx, (key, title, typ, cat, start, end, fee, mx, prize, team, cert, mode, venue, tags, level, target, extra_inc) in enumerate(EVENTS):
        s_dt = D(start)
        upcoming = s_dt > NOW
        e_dt = D(end) if end else None
        eid = uid('event', key)
        pool, weights = [], []
        for s in dkte:
            pool.append(s)
            weights.append(s['_p'] ** 1.2 + 0.03)
        chosen = {}
        # DKTE participants, weighted by engagement
        scale = 0.62 if typ in ('workshop', 'competition') else 0.75
        want = round(target * scale) if team == 'solo' else max(6, target // 3)
        champions = [s for s in dkte if s['_p'] >= 1.0]
        tries = 0
        while len(chosen) < want and tries < 5000:
            tries += 1
            s = rng.choices(pool, weights)[0]
            chosen[s['id']] = s
        for c in champions:                       # top three never miss an event
            chosen[c['id']] = c
        # participants from other colleges for open events
        out_share = OUTSIDE_FRIENDLY.get(key, 0.04)
        n_out = int(round(want * out_share))
        for s in rng.sample(outside, min(n_out, len(outside))):
            chosen[s['id']] = s
        # a few demo students sit out core "talk" events; keep deterministic
        rows = []
        for s in chosen.values():
            days_before = 2 + rng.betavariate(1.3, 2.6) * 19         # most sign up close to the deadline
            reg_at = s_dt - timedelta(days=days_before, hours=rng.randint(0, 20), minutes=rng.randint(0, 59))
            if upcoming:                                              # already registered over the last ~2 weeks
                reg_at = NOW - timedelta(days=rng.uniform(0.2, 16), hours=rng.randint(0, 12))
            r = rng.random()
            p_att = min(0.97, 0.50 + 0.45 * s['_p'] + (0.05 if typ == 'workshop' else 0))
            status = ('registered' if upcoming else 'attended') if s['_p'] >= 1.0 else 'cancelled' if r < 0.05 else ('registered' if upcoming else ('attended' if rng.random() < p_att else 'registered'))
            members = None
            team_name = None
            if team != 'solo':
                size = rng.choice([2, 3, 3, 4])
                mates = rng.sample([m for m in dkte if m['id'] != s['id']], size - 1)
                members = [s] + mates
                team_name = f"{rng.choice(['Data', 'Quant', 'Neural', 'Pixel', 'Tensor', 'Vector', 'Delta', 'Sigma', 'Alpha', 'Gradient'])} {rng.choice(['Wranglers', 'Ninjas', 'Pilots', 'Forge', 'Labs', 'Minds', 'Squad', 'Owls', 'Hawks', 'Titans'])}"
            people = members or [s]
            rd = {
                'registration_type': 'team' if team != 'solo' else 'solo',
                'participant_details': {'name': s['full_name'], 'email': s['email'], 'college': s['college'],
                                        'branch': s['branch'], 'year': s['year'], 'gender': s['gender']},
                'team_members': [{'name': p['full_name'], 'email': p['email'], 'college': p['college'],
                                  'branch': p['branch'], 'year': p['year'], 'gender': p['gender'], 'phone': ''} for p in people],
                'additional_info': {'branch': s['branch'], 'dietaryRestrictions': rng.choice(['None', 'None', 'None', 'Vegetarian', 'Vegetarian', 'Jain'])},
            }
            rows.append({'id': uid('reg', f'{key}-{s["id"]}'), 'user_id': s['id'], 'event_id': eid, 'team_name': team_name,
                         'status': status, 'registration_data': rd, 'registered_at': reg_at.isoformat(), '_n': len(people)})
        # capacity: drop last registrations beyond max (keep earliest)
        rows.sort(key=lambda x: x['registered_at'])
        total, keep = 0, []
        for r_ in rows:
            n = 0 if r_['status'] == 'cancelled' else r_['_n']
            if mx and total + n > mx:
                continue
            total += n
            keep.append(r_)
        current = total
        attended_regs = [r_ for r_ in keep if r_['status'] == 'attended']
        attended_people = sum(r_['_n'] for r_ in attended_regs)
        for r_ in keep:
            r_.pop('_n')
            regs.append(r_)

        if cert and not upcoming:
            for r_ in attended_regs:
                u = next(s for s in students if s['id'] == r_['user_id'])
                certs.append({
                    'id': uid('cert', f'{key}-{u["id"]}'),
                    'certificate_code': 'CLU-' + uuid.uuid5(NS, f'{key}-{u["id"]}').hex[:10].upper(),
                    'event_id': eid, 'club_id': DSSA_ID, 'user_id': u['id'],
                    'recipient_name': u['full_name'], 'recipient_email': u['email'],
                    'event_title': title, 'club_name': 'DSSA',
                    'template_config': {'demo': True},
                    'issued_at': ((e_dt or s_dt) + timedelta(days=2)).isoformat(),
                })

        events.append({
            'id': eid, 'title': title,
            'description': f'{DESC[typ]} Sample event for demonstration.',
            'club_id': DSSA_ID, 'college': DKTE, 'category': cat, 'type': typ, 'mode': mode, 'venue': venue,
            'start_date': s_dt.isoformat(), 'end_date': e_dt.isoformat() if e_dt else None,
            'registration_deadline': (D(UPCOMING_DEADLINE[key]) if key in UPCOMING_DEADLINE else s_dt - timedelta(days=3 if upcoming else 2)).isoformat(),
            'max_participants': mx, 'current_participants': current, 'entry_fee': fee, 'prize_pool': prize,
            'status': 'published' if upcoming else 'completed', 'tags': tags, 'requirements': ['Laptop'] if typ in ('workshop', 'competition', 'hackathon') else None,
            'contact_info': {'demo': True, 'qr_enabled': True, 'certificates_enabled': cert, 'email': None, 'phone': None,
                             'custom_questions': []},
            'image_url': None, 'team_size': team, 'duration': 'Multi-day' if end else '1 day', 'level': level,
            'created_by': owner,
        })

        # finances (only for events that already happened)
        def exp(cat_, amt, vendor=None, typ_='expense', note=None):
            if amt > 0:
                expenses.append({'id': uid('exp', f'{key}-{cat_}-{typ_}'), 'event_id': eid, 'category': cat_, 'amount': amt,
                                 'vendor': vendor, 'payment_method': rng.choice(['UPI', 'Cash', 'Bank transfer']),
                                 'incurred_at': s_dt.isoformat(), 'notes': note, 'created_by': core[0]['id'], 'type': typ_})
        if upcoming:
            continue
        per_head = 45 if typ in ('workshop', 'hackathon', 'competition') else 25
        exp('Refreshments', round(per_head * max(attended_people, 10) / 10) * 10, 'Campus canteen')
        exp('Printing and certificates', 40 * max(len(attended_regs), 5) if cert else 600, 'Campus print shop')
        exp('Marketing', rng.choice([400, 600, 800]), 'Poster printing')
        if prize:
            exp('Prizes', prize, None, note='Prize pool paid out')
        if typ == 'seminar' and key in ('talk', 'clinic'):
            exp('Speaker honorarium', rng.choice([3000, 5000]), 'Guest speaker')
        if typ == 'hackathon':
            exp('Venue and equipment', 6000, 'Auditorium and AV')
            exp('Food', 9000, 'Caterer')
        if extra_inc:
            exp('Sponsorship', extra_inc, rng.choice(['Local IT firm', 'Alumni network', 'EdTech sponsor']), typ_='income')
        # reuse of exp for prizes would duplicate with prize_pool in analytics -> keep prize only in prize_pool
        expenses[:] = [x for x in expenses if not (x['event_id'] == eid and x['category'] == 'Prizes')]

    # memberships (DSSA): active students always, casual half; 3 moderators
    members = []
    for i, s in enumerate(dkte):
        if s['_p'] >= 0.62 or (s['_p'] >= 0.30 and i % 2 == 0):
            joined = D('2025-07-20T10:00') + timedelta(days=rng.randint(0, 420))
            members.append({'id': uid('mem', s['id']), 'user_id': s['id'], 'club_id': DSSA_ID,
                            'role': 'moderator' if s in core else 'member', 'joined_at': joined.isoformat(),
                            'is_owner': False, 'verified_via_pin': False})
    # a few students from other colleges follow the club too
    for s in outside[:4]:
        members.append({'id': uid('mem', s['id']), 'user_id': s['id'], 'club_id': DSSA_ID, 'role': 'member',
                        'joined_at': (D('2026-02-01T10:00') + timedelta(days=rng.randint(0, 200))).isoformat(),
                        'is_owner': False, 'verified_via_pin': False})
    return students, events, regs, certs, expenses, members


def xp_table(students, regs, certs, members):
    reg_c, att_c, cert_c, mem_c = {}, {}, {}, {}
    for r in regs:
        if r['status'] != 'cancelled':
            reg_c[r['user_id']] = reg_c.get(r['user_id'], 0) + 1
        if r['status'] == 'attended':
            att_c[r['user_id']] = att_c.get(r['user_id'], 0) + 1
    for c in certs:
        cert_c[c['user_id']] = cert_c.get(c['user_id'], 0) + 1
    for m in members:
        mem_c[m['user_id']] = mem_c.get(m['user_id'], 0) + 1
    rows = []
    for s in students:
        i = s['id']
        xp = reg_c.get(i, 0) * 10 + att_c.get(i, 0) * 30 + cert_c.get(i, 0) * 50 + mem_c.get(i, 0) * 15
        rows.append((xp, s['full_name'], s['college'][:28], s['branch'][:18]))
    return sorted(rows, reverse=True)


def tier(xp):
    return 'Champion' if xp >= 1201 else 'Innovator' if xp >= 601 else 'Achiever' if xp >= 301 else 'Contender' if xp >= 101 else 'Explorer'


def main(mode):
    if mode == 'remove':
        return remove()
    students, events, regs, certs, expenses, members = build()
    clean = lambda rows: [{k: v for k, v in r.items() if not k.startswith('_')} for r in rows]
    table = xp_table(students, regs, certs, members)
    tiers = {}
    for xp, *_ in table:
        tiers[tier(xp)] = tiers.get(tier(xp), 0) + 1
    print(f'students {len(students)}  events {len(events)}  registrations {len(regs)}  certificates {len(certs)}  expenses/income {len(expenses)}  memberships {len(members)}')
    att = sum(1 for r in regs if r['status'] == 'attended'); act = sum(1 for r in regs if r['status'] != 'cancelled')
    print(f'attendance {att}/{act} = {round(100 * att / act)}%   tiers {tiers}')
    print('top 8 by XP:'); [print(f'  {x[0]:5d}  {x[1]:22s} {x[2]:28s} {x[3]}') for x in table[:8]]
    if mode != 'apply':
        return
    students_rows = clean([{k: v for k, v in s.items()} for s in students])
    insert('users', students_rows)
    insert('events', events)
    insert('event_registrations', clean(regs))
    insert('issued_certificates', certs)
    insert('event_expenses', expenses)
    insert('club_memberships', members, conflict='user_id,club_id')
    # recompute DSSA club counters
    st, mem = call(f'club_memberships?select=id&club_id=eq.{DSSA_ID}&limit=1', prefer='count=exact')
    st2, evs = call(f'events?select=id&club_id=eq.{DSSA_ID}')
    mcount = len(call(f'club_memberships?select=id&club_id=eq.{DSSA_ID}')[1])
    call(f'clubs?id=eq.{DSSA_ID}', 'PATCH', {'members_count': mcount, 'events_hosted_count': len(evs)}, 'return=minimal')
    print('applied. DSSA members_count', mcount, 'events_hosted_count', len(evs))


def remove():
    st, evs = call("events?select=id&contact_info->>demo=eq.true")
    ids = [e['id'] for e in evs]
    if ids:
        call(f"issued_certificates?event_id=in.({','.join(ids)})", 'DELETE')
    call(f"issued_certificates?recipient_email=like.*@{DEMO_DOMAIN}", 'DELETE')
    st, _ = call("events?contact_info->>demo=eq.true", 'DELETE')           # cascades registrations + expenses
    st2, _ = call(f"users?email=like.*@{DEMO_DOMAIN}", 'DELETE')           # cascades memberships + registrations
    st3, evs = call(f'events?select=id&club_id=eq.{DSSA_ID}')
    mcount = len(call(f'club_memberships?select=id&club_id=eq.{DSSA_ID}')[1])
    call(f'clubs?id=eq.{DSSA_ID}', 'PATCH', {'members_count': mcount, 'events_hosted_count': len(evs)}, 'return=minimal')
    print('removed demo data', st, st2, '; DSSA members', mcount, 'events', len(evs))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'plan')
