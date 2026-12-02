-- =====================================================================
-- Seed: engineering colleges of Kolhapur & Sangli districts -- clubs + events
-- Run in the Supabase SQL editor AFTER init-database-v2.sql and migrations.
-- Idempotent: fixed UUIDs + ON CONFLICT DO NOTHING, safe to re-run.
--
-- Source: public web pages (college sites, club/department PDF reports,
-- aggregator listings), researched 2026-12. NOT verified with the colleges.
--   * All clubs are seeded with is_verified = false, created_by = NULL and
--     contact_email = NULL. Nobody "owns" them yet; an organizer must claim
--     a club (see README note at the bottom).
--   * All events are historical -> status 'completed'. The student Browse
--     page only lists status = 'published' with a future deadline, so these
--     rows enrich club pages/analytics but will NOT appear in Browse.
--   * Event start times are a 10:00 IST placeholder (real times unknown).
--     registration_deadline is NOT NULL in the schema, so it is set to one
--     day before start as a placeholder.
--   * `college` strings match lib/colleges.ts exactly (except Sanjay
--     Ghodawat University, which is absent from that list).
--   * contact_info.source holds the URL each row came from;
--     contact_info.confidence is 'documented' or 'inferred' (title/type
--     guessed from the report wording).
-- =====================================================================

-- ---------------------------------------------------------------------
-- CLUBS
-- ---------------------------------------------------------------------
INSERT INTO clubs (id, name, tagline, description, category, college, is_verified, members_count, events_hosted_count, credibility_score, created_by) VALUES

-- Walchand College of Engineering, Sangli
('c1000000-0000-4000-8000-000000000001', 'SOFTA', 'Students'' Organization For Technical Activities', 'Runs technical competitions at Walchand College of Engineering such as Techfusion and CODE IT.', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000002', 'EESA WCE', 'Oldest club at WCE Sangli', 'Conducts technical and non-technical sessions including group discussions, debates, and the events AZIMUTH and GAUDIUM. Described as the first established club at WCE.', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000003', 'MESA-MESC', 'Mechanical Engineering Students'' Association', 'Mechanical department association known for the VERTEX program and events such as ELECTUS and TECHNOBUZZ.', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000004', 'CESA WCE', 'Civil Engineering Students'' Association', 'Civil department association; organizes the national-level symposium AAKAR.', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000005', 'Electronics Students'' Association WCE', 'Electronics department association', 'Runs technical events such as ElectroVision and ELECTROVERT (event names unconfirmed with the department).', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000006', 'Walchand Linux Users'' Group (WLUG)', 'Open-source community of WCE', 'Technical club organizing workshops and technical and social events.', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000007', 'ACM Student Chapter WCE', 'ACM at Walchand', 'WCE student chapter of the Association for Computing Machinery.', 'Technical', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000008', 'Rotaract Club of WCE', 'Service above self', 'Rotaract club focused on social and soft-skill development at WCE.', 'Social Service', 'Walchand College of Engineering, Sangli', false, 0, 0, 0, NULL),

-- KIT's College of Engineering, Kolhapur
('c1000000-0000-4000-8000-000000000009', 'ISTE Student Chapter KIT', 'ISTE at KIT Kolhapur', 'ISTE student chapter at KIT''s College of Engineering; publishes yearly event reports (2024-25 available).', 'Technical', 'Kolhapur Institute of Technology''s College of Engineering(Autonomous), Kolhapur', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000010', 'AURA', 'Student activity cell for arts and culture', 'Arts and cultural student activity cell at KIT; organized the Ganesh Festival (Sept 2024) with other clubs.', 'Arts', 'Kolhapur Institute of Technology''s College of Engineering(Autonomous), Kolhapur', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000011', 'Society of Women Engineers KIT', 'SWE Kolhapur affiliate', 'Kolhapur affiliate of the Society of Women Engineers at KIT; publishes semester newsletters.', 'Technical', 'Kolhapur Institute of Technology''s College of Engineering(Autonomous), Kolhapur', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000012', 'E-Cell KIT', 'Entrepreneurship Cell', 'Entrepreneurship cell of KIT''s College of Engineering.', 'Entrepreneurship', 'Kolhapur Institute of Technology''s College of Engineering(Autonomous), Kolhapur', false, 0, 0, 0, NULL),

-- DKTE, Ichalkaranji (ACSES, AISA and DSSA already exist in the live DB as real clubs, so they are not seeded)
('c1000000-0000-4000-8000-000000000014', 'CodeChef DKTE Chapter', 'Competitive coding club', 'CodeChef campus chapter in the DKTE CSE department.', 'Technical', 'Dattajirao Kadam Technical Education Society''s Textile & Engineering Institute, Ichalkaranji.', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000015', 'OWASP DKTE', 'Cyber security club', 'OWASP student chapter at DKTE focused on application security; held a club exhibition.', 'Technical', 'Dattajirao Kadam Technical Education Society''s Textile & Engineering Institute, Ichalkaranji.', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000016', 'IEEE Computer Society DKTE', 'IEEE CS student chapter', 'IEEE Computer Society chapter; past events include Code Spark, open to students from other colleges.', 'Technical', 'Dattajirao Kadam Technical Education Society''s Textile & Engineering Institute, Ichalkaranji.', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000017', 'CSI DKTE', 'Computer Society of India chapter', 'CSI student chapter participating in DKTE''s CSE club exhibition.', 'Technical', 'Dattajirao Kadam Technical Education Society''s Textile & Engineering Institute, Ichalkaranji.', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000018', 'IEEE AESS DKTE', 'IEEE Aerospace and Electronic Systems Society', 'IEEE AESS student branch chapter in the Electronics and Telecommunication department.', 'Technical', 'Dattajirao Kadam Technical Education Society''s Textile & Engineering Institute, Ichalkaranji.', false, 0, 0, 0, NULL),

-- TKIET, Warananagar
('c1000000-0000-4000-8000-000000000019', 'ACES TKIET', 'Association of Computer Engineering Students', 'Computer Science and Engineering student association at TKIET Warananagar.', 'Technical', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000020', 'MESA TKIET', 'Mechanical Engineering Students'' Association', 'Mechanical department association at TKIET; held an Engineers'' Day event on 15 Sept 2025.', 'Technical', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000021', 'ETESA TKIET', 'Electronics and Telecommunication Engineering Student Association', 'E&TC student association; ran a coding competition in January 2025.', 'Technical', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000022', 'MCA Student Association TKIET', 'MCA department association', 'Student association of the MCA department; organized TECHNOPARV 2K25.', 'Technical', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', false, 0, 0, 0, NULL),

-- DYPCET, Kolhapur
('c1000000-0000-4000-8000-000000000023', 'GDSC DYPCET', 'Google Developer Student Club', 'Student-run club running workshops and talks on web development, Android and AI.', 'Technical', 'D.Y. Patil College of Engineering and Technology, Kolhapur', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000024', 'MLSA DYPCET', 'Microsoft Learn Student Ambassadors', 'Microsoft Learn Student Ambassadors chapter empowering students to lead in their communities.', 'Technical', 'D.Y. Patil College of Engineering and Technology, Kolhapur', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000025', 'Data Science Student Association DYPCET', 'Data science with sub-clubs', 'Association with sub-clubs for literature and speaking, research and development, and entrepreneurship.', 'Technical', 'D.Y. Patil College of Engineering and Technology, Kolhapur', false, 0, 0, 0, NULL),

-- RIT, Islampur (Walwa, Sangli)
('c1000000-0000-4000-8000-000000000026', 'ISTE Student Chapter RIT', 'ISTE at Rajarambapu Institute', 'ISTE student chapter at RIT; programs listed in the 2023-24 annual report.', 'Technical', 'K. E. Society''s Rajarambapu Institute of Technology, Walwa, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000027', 'Cultural Cell RIT', 'Culture and arts at RIT', 'Cultural cell organizing the annual youth festival and cultural programs.', 'Cultural', 'K. E. Society''s Rajarambapu Institute of Technology, Walwa, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000028', 'Gymkhana RIT', 'Sports and fitness at RIT', 'Sports gymkhana of Rajarambapu Institute of Technology.', 'Sports', 'K. E. Society''s Rajarambapu Institute of Technology, Walwa, Sangli', false, 0, 0, 0, NULL),

-- ADCET, Ashta (Sangli)
('c1000000-0000-4000-8000-000000000029', 'ASTRA', 'Aeronautical Engineering Students'' Association', 'Aeronautical department student forum, incepted in 2014.', 'Technical', 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000030', 'EESA ADCET', 'Electrical Engineering Student Association', 'Electrical department association; organized Innovation 2K24 and freshers'' welcome events.', 'Technical', 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000031', 'ISTE Student Chapter ADCET', 'ISTE at ADCET', 'ISTE student chapter; hosts poster presentation events.', 'Technical', 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000032', 'TPC Student Association (Team Campus)', 'Training and placement volunteers', 'Student association of 50+ volunteers supporting recruitment drives and technical events.', 'Technical', 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', false, 0, 0, 0, NULL),

-- Bharati Vidyapeeth's College of Engineering, Kolhapur
('c1000000-0000-4000-8000-000000000033', 'IEEE Student Branch BVCOEK', 'IEEE at Bharati Vidyapeeth Kolhapur', 'IEEE student branch of Bharati Vidyapeeth''s College of Engineering, Kolhapur.', 'Technical', 'Bharati Vidyapeeth''s College of Engineering, Kolhapur', false, 0, 0, 0, NULL),
('c1000000-0000-4000-8000-000000000034', 'BVCOE Quiz Club (BQC)', 'Keeping the quizzing tradition alive', 'Quiz club continuing the long-standing quizzing tradition at the college.', 'Literary', 'Bharati Vidyapeeth''s College of Engineering, Kolhapur', false, 0, 0, 0, NULL),

-- Sanjay Ghodawat University, Atigre (name not present in lib/colleges.ts)
('c1000000-0000-4000-8000-000000000035', 'GDG on Campus SGU', 'Google Developer Group on Campus', 'GDG on Campus club launched together with Google Student Ambassadors at Sanjay Ghodawat University.', 'Technical', 'Sanjay Ghodawat University, Atigre, Kolhapur', false, 0, 0, 0, NULL)
ON CONFLICT (id) DO NOTHING;

-- ---------------------------------------------------------------------
-- EVENTS (all historical => 'completed')
-- ---------------------------------------------------------------------
INSERT INTO events (id, title, description, club_id, college, category, type, mode, venue, start_date, end_date, registration_deadline, max_participants, current_participants, entry_fee, prize_pool, status, tags, requirements, contact_info, image_url, team_size, duration, level, created_by) VALUES

('e1000000-0000-4000-8000-000000000001', 'AAKAR 2024',
 'National-level symposium organized by CESA, theme "UDGAM - Source of Sustainable Development".',
 'c1000000-0000-4000-8000-000000000004', 'Walchand College of Engineering, Sangli', 'Engineering', 'conference', 'offline', 'Walchand College of Engineering, Sangli',
 '2024-10-18 10:00:00+05:30', '2024-10-20 18:00:00+05:30', '2024-10-17 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['civil','symposium','sustainability','national-level'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "documented", "source": "https://walchandsangli.ac.in/campus-life/student-clubs/"}',
 NULL, 'solo', 'Multi-day', NULL, NULL),

('e1000000-0000-4000-8000-000000000002', 'Innovation 2K24',
 'Electrical department event organized by EESA, ADCET Ashta.',
 'c1000000-0000-4000-8000-000000000030', 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', 'Technology', 'competition', 'offline', 'ADCET, Ashta',
 '2024-03-22 10:00:00+05:30', NULL, '2024-03-21 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['electrical','innovation'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "inferred (type guessed)", "source": "https://www.adcet.ac.in/activity/innovation-2k24"}',
 NULL, 'solo', '1 day', NULL, NULL),

-- DATE UNCERTAIN: sources say 8 Oct and 10 Oct 2026. Verify on adcet.ac.in before use.
('e1000000-0000-4000-8000-000000000003', 'DISCOVERY 2K26',
 'Flagship national-level technical festival of ADCET Ashta: one-day, on-campus, 28 events across 11 departments.',
 NULL, 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', 'Technology', 'competition', 'offline', 'ADCET, Ashta',
 '2026-10-10 10:00:00+05:30', NULL, '2026-10-09 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['technical-fest','national-level','multi-department'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "documented; date conflicting (8 vs 10 Oct)", "source": "https://internshala.com/competitions/discovery-2k26-national-level-technical-fest/"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e1000000-0000-4000-8000-000000000004', 'Infotsav 2K26',
 'Two-day tech fest of the IT department at RIT: coding, gaming and creative events; 8+ events, prize pool over Rs 50,000.',
 NULL, 'K. E. Society''s Rajarambapu Institute of Technology, Walwa, Sangli', 'Technology', 'competition', 'offline', 'Rajarambapu Institute of Technology, Islampur',
 '2026-02-25 10:00:00+05:30', '2026-02-26 18:00:00+05:30', '2026-02-24 10:00:00+05:30',
 NULL, 0, 0, 50000, 'completed', ARRAY['coding','gaming','tech-fest','it-department'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "documented (student-made page)", "source": "https://abhijeetg10.github.io/Infotsav"}',
 NULL, 'solo', 'Multi-day', NULL, NULL),

('e1000000-0000-4000-8000-000000000005', 'ETESA Coding Competition 2025',
 'Coding competition organized by the Electronics and Telecommunication Engineering Student Association.',
 'c1000000-0000-4000-8000-000000000021', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 'Technology', 'competition', 'offline', 'TKIET, Warananagar',
 '2025-01-27 10:00:00+05:30', NULL, '2025-01-26 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['coding','competition','e&tc'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "documented", "source": "https://etesa2024-25.netlify.app/documents/coding.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e1000000-0000-4000-8000-000000000006', 'Engineers'' Day 2025 (MESA)',
 'Engineers'' Day event organized by the Mechanical Engineering Students'' Association.',
 'c1000000-0000-4000-8000-000000000020', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 'Engineering', 'seminar', 'offline', 'TKIET, Warananagar',
 '2025-09-15 10:00:00+05:30', NULL, '2025-09-14 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['engineers-day','mechanical'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "inferred (type guessed)", "source": "https://www.tkietwarana.ac.in/upload/dptmech/MESA-2025-26.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e1000000-0000-4000-8000-000000000007', 'TECHNOPARV 2K25',
 'Department event of the MCA department at TKIET Warananagar.',
 'c1000000-0000-4000-8000-000000000022', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 'Technology', 'competition', 'offline', 'TKIET, Warananagar',
 '2025-10-08 10:00:00+05:30', NULL, '2025-10-07 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['mca','technical-event'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "inferred (year and type from report wording)", "source": "https://tkietwarana.ac.in/upload/dptmca/Association/Department%20Activity%20Report.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e1000000-0000-4000-8000-000000000008', 'CSE Clubs Exhibition (Engineers'' Day 2023)',
 'Inauguration of the CSE clubs with booths from ACSES, CodeChef, OWASP, IEEE and CSI showcasing focus areas and past projects.',
 NULL, 'Dattajirao Kadam Technical Education Society''s Textile & Engineering Institute, Ichalkaranji.', 'Technology', 'seminar', 'offline', 'DKTE, Ichalkaranji',
 '2023-09-15 10:00:00+05:30', NULL, '2023-09-14 10:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['clubs','exhibition','cse'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "inferred (Sept 2023, Engineers'' Day = 15 Sept)", "source": "https://dkte.netlify.app/clubs/past%20events/owasp/Exhibition.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e1000000-0000-4000-8000-000000000009', 'Republic Day 2025 Program with Alumni Session',
 'Republic Day program at KIT''s College of Engineering including a session with alumni.',
 NULL, 'Kolhapur Institute of Technology''s College of Engineering(Autonomous), Kolhapur', 'Cultural', 'seminar', 'offline', 'KIT''s College of Engineering, Kolhapur',
 '2025-01-26 09:00:00+05:30', NULL, '2025-01-25 09:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['republic-day','alumni'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "inferred (type guessed)", "source": "https://www.kitcoek.in/documents/studentClubs/24-25/ISTE%20event%2024-25.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e1000000-0000-4000-8000-000000000010', 'Lead College Volleyball Tournament 2026',
 'Shivaji University Lead College volleyball tournament hosted at the Bharati Vidyapeeth campus.',
 NULL, 'Bharati Vidyapeeth''s College of Engineering, Kolhapur', 'Sports', 'sports', 'offline', 'Bharati Vidyapeeth''s College of Engineering, Kolhapur',
 '2026-03-16 09:00:00+05:30', NULL, '2026-03-15 09:00:00+05:30',
 NULL, 0, 0, NULL, 'completed', ARRAY['volleyball','tournament','lead-college'], NULL,
 '{"qr_enabled": false, "certificates_enabled": false, "seeded": true, "confidence": "documented", "source": "https://coekolhapur.bharatividyapeeth.edu/media/pdf/BVCOEK_ACTIVITY_REPORT_25_26_160626.pdf"}',
 NULL, 'group_4+', '1 day', NULL, NULL)
ON CONFLICT (id) DO NOTHING;

-- Keep the denormalised counters honest for the seeded clubs
UPDATE clubs c
SET events_hosted_count = (SELECT COUNT(*) FROM events e WHERE e.club_id = c.id AND e.status = 'completed')
WHERE c.id::text LIKE 'c1000000-0000-4000-8000-%';

-- ---------------------------------------------------------------------
-- FOUND BUT NOT SEEDED (no date or too vague). Add once confirmed:
--   WCE:   Euphoria (annual cultural fest), VISION (tech symposium, 2014 listing),
--          Techfusion, CODE IT (SOFTA), AZIMUTH, GAUDIUM (EESA), VERTEX, ELECTUS,
--          TECHNOBUZZ (MESA-MESC), ElectroVision / ELECTROVERT (Electronics)
--   KIT:   Meraki (annual fest, ~March), AURA Ganesh Festival (Sept 2024),
--          Sprinters program (Walk With World, 2024), clubs Shourya / Walk With World
--   DKTE:  Byte Saga (ACSES), Code Spark (IEEE CS), technical symposium
--   RIT:   Hackathon 2K23, annual youth festival
--   TKIET: ACES activity of 31 Jan 2025 (10:00-12:30)
--   SGU:   GDG on Campus + Google Student Ambassadors inauguration (undated)
--   DYPCET: MUN, technical fest, cultural fest (no names/dates)
--   No club/event data found at all: Nanasaheb Mahadik (Peth),
--          Jaywant College of Engineering & Management (Killemachindragad)
-- ---------------------------------------------------------------------

-- CLAIMING A SEEDED CLUB: clubs have contact_email = NULL and created_by = NULL,
-- so /api/club-access/send-otp (which checks creator, admin membership or
-- matching contact_email) will reject everyone. To hand a club to its real
-- organizer, run for each club:
--   UPDATE clubs SET contact_email = '<official club email>' WHERE id = '<club id>';
-- then that email can request the OTP and become admin via the normal flow.
