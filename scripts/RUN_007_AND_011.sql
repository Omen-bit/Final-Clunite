-- =====================================================================
-- Bundle: migrations 007 + 011. Paste into the Supabase SQL editor and run once.
--   007: adds events.views (event page view counter)
--   011: register_for_event uses auth.uid() and blocks placeholder events
--        (also fixes double-counted participants; supersedes 010)
-- Both are safe to re-run.
-- =====================================================================

-- ---------- 007_add_event_views ----------
ALTER TABLE events 
ADD COLUMN IF NOT EXISTS views INTEGER DEFAULT 0;
COMMENT ON COLUMN events.views IS 'Tracks the number of times this event has been viewed';

-- ---------- 011_register_for_event_use_auth_uid ----------
-- Migration 011: register_for_event must act as the logged-in user.
--
-- Before: the function was SECURITY DEFINER and trusted the caller-supplied
-- p_user_id, so anyone with the public anon key could register (or spam
-- registrations for) any user.
-- Now: the caller must be authenticated and p_user_id must equal auth.uid().
-- The parameter is kept so the existing client call does not change.
--
-- Also in this migration:
--   * keeps the placeholder-event check from migration 010;
--   * recomputes current_participants from the registrations instead of adding
--     p_participant_count. With migration 008's trigger in place, the old
--     "+ p_participant_count" ran AFTER the trigger had already recalculated the
--     count, so every registration was counted twice. Recomputing is correct
--     whether or not the trigger exists;
--   * pins search_path and limits EXECUTE to authenticated users.
--
-- Safe to re-run. Requires migration 006 (and, ideally, 008). Supersedes 010.

CREATE OR REPLACE FUNCTION public.register_for_event(
  p_event_id UUID,
  p_user_id UUID,
  p_team_name VARCHAR,
  p_registration_data JSONB,
  p_participant_count INTEGER
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
  v_current INTEGER;
  v_max INTEGER;
  v_deadline TIMESTAMP WITH TIME ZONE;
  v_contact JSONB;
  v_registration JSONB;
BEGIN
  IF v_uid IS NULL THEN
    RAISE EXCEPTION 'You must be signed in to register';
  END IF;

  IF p_user_id IS DISTINCT FROM v_uid THEN
    RAISE EXCEPTION 'You can only register yourself';
  END IF;

  IF p_participant_count IS NULL OR p_participant_count < 1 THEN
    RAISE EXCEPTION 'Participant count must be at least 1';
  END IF;

  -- Check capacity and deadline under lock
  SELECT current_participants, max_participants, registration_deadline, contact_info
  INTO v_current, v_max, v_deadline, v_contact
  FROM public.events
  WHERE id = p_event_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Event not found';
  END IF;

  IF COALESCE(v_contact ->> 'placeholder', 'false') = 'true' THEN
    RAISE EXCEPTION 'Registration for this event has not opened yet';
  END IF;

  IF NOW() > v_deadline THEN
    RAISE EXCEPTION 'Registration deadline has passed';
  END IF;

  IF v_max IS NOT NULL AND v_current + p_participant_count > v_max THEN
    RAISE EXCEPTION 'Event is full';
  END IF;

  -- Insert registration for the authenticated user
  INSERT INTO public.event_registrations (
    user_id,
    event_id,
    team_name,
    status,
    registration_data
  )
  VALUES (
    v_uid,
    p_event_id,
    p_team_name,
    'registered',
    p_registration_data
  )
  RETURNING to_jsonb(public.event_registrations.*) INTO v_registration;

  -- Recompute the participant count (same rule as migration 008's trigger):
  -- cancelled rows count 0, team registrations count their members, others 1.
  UPDATE public.events e
  SET current_participants = (
        SELECT COALESCE(SUM(
          CASE
            WHEN r.status = 'cancelled' THEN 0
            WHEN r.registration_data ? 'team_members'
                 AND jsonb_typeof(r.registration_data -> 'team_members') = 'array'
              THEN jsonb_array_length(r.registration_data -> 'team_members')
            ELSE 1
          END
        ), 0)
        FROM public.event_registrations r
        WHERE r.event_id = e.id
      ),
      updated_at = NOW()
  WHERE e.id = p_event_id;

  RETURN v_registration;
END;
$$;

REVOKE ALL ON FUNCTION public.register_for_event(UUID, UUID, VARCHAR, JSONB, INTEGER) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.register_for_event(UUID, UUID, VARCHAR, JSONB, INTEGER) TO authenticated;

-- Reverting: re-run migration 006's version of the function, then
--   GRANT EXECUTE ON FUNCTION public.register_for_event(UUID, UUID, VARCHAR, JSONB, INTEGER) TO PUBLIC;
