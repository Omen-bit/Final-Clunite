-- Migration 010: refuse registration for placeholder events.
--
-- Placeholder events (contact_info.placeholder = true, e.g. the rows from
-- scripts/seed-kolhapur-sangli-upcoming.sql) are not announced yet. The app
-- already hides the register button; this stops direct RPC calls too.
--
-- Same signature and behaviour as migration 006, plus one extra check.
-- Safe to re-run (CREATE OR REPLACE).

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
AS $$
DECLARE
  v_current INTEGER;
  v_max INTEGER;
  v_deadline TIMESTAMP WITH TIME ZONE;
  v_contact JSONB;
  v_registration JSONB;
BEGIN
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

  -- Insert registration
  INSERT INTO public.event_registrations (
    user_id,
    event_id,
    team_name,
    status,
    registration_data
  )
  VALUES (
    p_user_id,
    p_event_id,
    p_team_name,
    'registered',
    p_registration_data
  )
  RETURNING to_jsonb(public.event_registrations.*) INTO v_registration;

  -- Update event participant count
  UPDATE public.events
  SET current_participants = current_participants + p_participant_count,
      updated_at = NOW()
  WHERE id = p_event_id;

  RETURN v_registration;
END;
$$;
