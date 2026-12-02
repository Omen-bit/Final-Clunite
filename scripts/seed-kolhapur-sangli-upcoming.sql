-- =====================================================================
-- Seed: SAMPLE upcoming events for Kolhapur & Sangli colleges
-- Run AFTER scripts/seed-kolhapur-sangli.sql (it links to those clubs).
-- Idempotent: fixed UUIDs + ON CONFLICT DO NOTHING.
--
-- These are SAMPLE events, not announcements: the next yearly edition of fests
-- that really ran before, dated by the previous edition.
--   * contact_info.demo = true -> Browse shows a "Sample data" badge
--   * contact_info.based_on    -> the edition each row was copied from
--   * Registration closes within about a month (late Dec 2026) so the card's "time left" stays short.
--   * They are open for registration (status 'published', future deadline), so
--     students can try the full flow. After running this file, run
--     scripts/demo-data/open_sample_events.py to add capacity and a few demo registrations.
--   * Replace each row with the real event once the club confirms dates.
--
-- Remove all of them at any time:
--   DELETE FROM events WHERE id::text LIKE 'e2000000-%';
-- =====================================================================

INSERT INTO events (id, title, description, club_id, college, category, type, mode, venue, start_date, end_date, registration_deadline, max_participants, current_participants, entry_fee, prize_pool, status, tags, requirements, contact_info, image_url, team_size, duration, level, created_by) VALUES

('e2000000-0000-4000-8000-000000000001', 'ETESA Coding Competition 2027',
 'Sample event for demonstration. The E&TC student association ran a coding competition on 27 Jan 2025; the next edition is expected around the same time. Details will be confirmed by the club.',
 'c1000000-0000-4000-8000-000000000021', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 'Technology', 'competition', 'offline', 'TKIET, Warananagar',
 '2027-01-09 10:00:00+05:30', NULL, '2026-12-14 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['coding','competition','e&tc'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "ETESA Coding Competition, 27 Jan 2025", "source": "https://etesa2024-25.netlify.app/documents/coding.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e2000000-0000-4000-8000-000000000002', 'Infotsav 2K27',
 'Sample event for demonstration. The IT department at RIT held its two-day tech fest on 25-26 Feb 2026 (coding, gaming, creative events); the next edition is expected around the same time. Details will be confirmed by the organizers.',
 NULL, 'K. E. Society''s Rajarambapu Institute of Technology, Walwa, Sangli', 'Technology', 'competition', 'offline', 'Rajarambapu Institute of Technology, Islampur',
 '2027-02-12 10:00:00+05:30', '2027-02-13 18:00:00+05:30', '2026-12-24 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['coding','gaming','tech-fest','it-department'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "Infotsav 2K26, 25-26 Feb 2026", "source": "https://abhijeetg10.github.io/Infotsav"}',
 NULL, 'solo', 'Multi-day', NULL, NULL),

('e2000000-0000-4000-8000-000000000003', 'Meraki 2027',
 'Sample event for demonstration. A student review names Meraki as the annual fest of KIT''s College of Engineering, usually held in March. Exact dates and events will be confirmed by the college.',
 NULL, 'Kolhapur Institute of Technology''s College of Engineering(Autonomous), Kolhapur', 'Cultural', 'cultural', 'offline', 'KIT''s College of Engineering, Kolhapur',
 '2027-03-15 10:00:00+05:30', NULL, '2026-12-31 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['annual-fest','cultural'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "Student review: annual fest usually in March (single unofficial source, date is a guess)", "source": "https://www.shiksha.com/college/college-of-engineering-kolhapur-kitcoek-24901/reviews"}',
 NULL, 'group_4+', '1 day', NULL, NULL),

('e2000000-0000-4000-8000-000000000004', 'MESA Technical Expo 2027',
 'Sample event for demonstration. The Mechanical Engineering Students'' Association at TKIET runs a technical expo; dates and programme will be confirmed by the association.',
 'c1000000-0000-4000-8000-000000000020', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 'Engineering', 'seminar', 'offline', 'TKIET, Warananagar',
 '2027-03-06 10:00:00+05:30', NULL, '2026-12-30 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['engineers-day','mechanical'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "MESA events at TKIET (Engineers'' Day event, 15 Sept 2025)", "source": "https://www.tkietwarana.ac.in/upload/dptmech/MESA-2025-26.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e2000000-0000-4000-8000-000000000005', 'TECHNOPARV 2K27',
 'Sample event for demonstration. The MCA department at TKIET ran TECHNOPARV 2K25 on 8 Oct 2025; the next edition is expected around the same time. Details will be confirmed by the department.',
 'c1000000-0000-4000-8000-000000000022', 'Tatyasaheb Kore Institute of Engineering and Technology, Warananagar', 'Technology', 'competition', 'offline', 'TKIET, Warananagar',
 '2027-01-16 10:00:00+05:30', NULL, '2026-12-17 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['mca','technical-event'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "TECHNOPARV 2K25, 8 Oct 2025", "source": "https://tkietwarana.ac.in/upload/dptmca/Association/Department%20Activity%20Report.pdf"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e2000000-0000-4000-8000-000000000006', 'DISCOVERY 2K27',
 'Sample event for demonstration. ADCET Ashta''s flagship national-level technical festival (28 events across 11 departments in the 2K26 edition, listed for 8 or 10 Oct 2026). The next edition is expected around the same time. Details will be confirmed by the college.',
 NULL, 'Annasaheb Dange College of Engineering and Technology, Ashta, Sangli', 'Technology', 'competition', 'offline', 'ADCET, Ashta',
 '2027-02-26 10:00:00+05:30', NULL, '2026-12-28 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['technical-fest','national-level','multi-department'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "DISCOVERY 2K26 (sources conflict: 8 vs 10 Oct 2026)", "source": "https://internshala.com/competitions/discovery-2k26-national-level-technical-fest/"}',
 NULL, 'solo', '1 day', NULL, NULL),

('e2000000-0000-4000-8000-000000000007', 'AAKAR 2027',
 'Sample event for demonstration. CESA at Walchand College of Engineering, Sangli ran the national-level symposium AAKAR on 18-20 Oct 2024 (theme "UDGAM"); the next edition is expected around the same time. Theme and dates will be confirmed by CESA.',
 'c1000000-0000-4000-8000-000000000004', 'Walchand College of Engineering, Sangli', 'Engineering', 'conference', 'offline', 'Walchand College of Engineering, Sangli',
 '2027-02-19 10:00:00+05:30', '2027-02-21 18:00:00+05:30', '2026-12-26 18:00:00+05:30',
 NULL, 0, 0, NULL, 'published', ARRAY['civil','symposium','national-level'], NULL,
 '{"demo": true, "qr_enabled": false, "certificates_enabled": false, "seeded": true, "based_on": "AAKAR 2024, 18-20 Oct 2024", "source": "https://walchandsangli.ac.in/campus-life/student-clubs/"}',
 NULL, 'solo', 'Multi-day', NULL, NULL)
ON CONFLICT (id) DO NOTHING;

-- Keep the denormalised counters honest for the seeded clubs
UPDATE clubs c
SET events_hosted_count = (SELECT COUNT(*) FROM events e WHERE e.club_id = c.id AND e.status = 'completed')
WHERE c.id::text LIKE 'c1000000-0000-4000-8000-%';
