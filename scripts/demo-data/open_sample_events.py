#!/usr/bin/env python3
"""
Turns the 7 placeholder events from scripts/seed-kolhapur-sangli-upcoming.sql into
open "sample data" events that students can really register for, and gives each a
few demo registrations so "slots filled" is not 0.

  * contact_info.placeholder -> removed, contact_info.demo = true (Browse shows "Sample data")
  * adds registrations from the demo students (users ending @demo.clunite.invalid)
  * `python scripts/demo-data/dssa_demo.py remove` deletes these events too (they carry demo=true)

Run from the repo root:  python scripts/demo-data/open_sample_events.py
Idempotent.
"""
import json, random, uuid, urllib.request, urllib.error
from datetime import datetime, timedelta, timezone

env = {}
for line in open('./.env.local', encoding='utf8'):
    line = line.strip()
    if line and not line.startswith('#') and '=' in line:
        k, v = line.split('=', 1)
        env[k] = v.strip().strip('"').strip("'")
URL, KEY = env['NEXT_PUBLIC_SUPABASE_URL'], env['SUPABASE_SERVICE_ROLE_KEY']
NS = uuid.UUID('6f1d1e0a-5d1b-4c52-9a43-0d5e5c0de000')
rng = random.Random(7)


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
        return e.code, e.read().decode()[:300]


ids = [f'e2000000-0000-4000-8000-00000000000{i}' for i in range(1, 8)]
st, events = call('events?select=*&id=in.(' + ','.join(ids) + ')')
st, demo = call('users?select=id,full_name,email,college,branch,year,gender&email=like.*@demo.clunite.invalid')
assert events and demo, 'run the upcoming seed and the DSSA demo data first'
now = datetime.now(timezone.utc)
regs = []
for e in events:
    ci = dict(e.get('contact_info') or {})
    ci.pop('placeholder', None)
    ci['demo'] = True
    desc = e['description'].replace('Placeholder listing. ', 'Sample event for demonstration. ')
    cap = 120 if e['type'] in ('conference', 'cultural') else 80
    call(f"events?id=eq.{e['id']}", 'PATCH', {'contact_info': ci, 'description': desc, 'max_participants': cap,
                                               'entry_fee': 0}, 'return=minimal')
    for u in rng.sample(demo, rng.randint(9, 24)):
        regs.append({
            'id': str(uuid.uuid5(NS, f"open-{e['id']}-{u['id']}")), 'user_id': u['id'], 'event_id': e['id'],
            'status': 'registered', 'registered_at': (now - timedelta(days=rng.uniform(0.1, 20))).isoformat(),
            'registration_data': {
                'registration_type': 'solo',
                'participant_details': {'name': u['full_name'], 'email': u['email'], 'college': u['college'],
                                        'branch': u['branch'], 'year': u['year'], 'gender': u['gender']},
                'team_members': [{'name': u['full_name'], 'email': u['email'], 'college': u['college'],
                                  'branch': u['branch'], 'year': u['year'], 'gender': u['gender'], 'phone': ''}],
                'additional_info': {'branch': u['branch'], 'dietaryRestrictions': 'None'},
            },
        })
for i in range(0, len(regs), 150):
    st, body = call('event_registrations?on_conflict=id', 'POST', regs[i:i + 150], 'resolution=ignore-duplicates,return=minimal')
    assert st < 300, body
for e in events:
    n = sum(1 for r in regs if r['event_id'] == e['id'])
    call(f"events?id=eq.{e['id']}", 'PATCH', {'current_participants': n}, 'return=minimal')
    print(f"{e['title'][:40]:40} open, {n} registered")
