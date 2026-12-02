-- Removes everything created by scripts/demo-data/dssa_demo.py.
-- (The script's `remove` command does the same through the API.)
-- Real rows are untouched; only the DSSA club counters are recomputed.

DELETE FROM issued_certificates
 WHERE recipient_email LIKE '%@demo.clunite.invalid'
    OR event_id IN (SELECT id FROM events WHERE contact_info->>'demo' = 'true');

DELETE FROM events WHERE contact_info->>'demo' = 'true';          -- cascades registrations and expenses
DELETE FROM users  WHERE email LIKE '%@demo.clunite.invalid';      -- cascades memberships and registrations

UPDATE clubs c
   SET members_count = (SELECT COUNT(*) FROM club_memberships m WHERE m.club_id = c.id),
       events_hosted_count = (SELECT COUNT(*) FROM events e WHERE e.club_id = c.id)
 WHERE c.id = 'd0118a43-13ee-42b9-9be7-11e0e409005f';
