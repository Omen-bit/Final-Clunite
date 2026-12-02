-- Migration 012: club claims.
--
-- Seeded clubs (scripts/seed-kolhapur-sangli.sql) have no owner. A signed-in
-- user can ask to claim one; a platform admin (users.role = 'admin') reviews
-- the request. On approval the user becomes the club's admin/owner.
--
-- Requires: clubs, users, club_memberships (incl. is_owner from migration 001).
-- Safe to re-run.

CREATE TABLE IF NOT EXISTS public.club_claims (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  club_id UUID NOT NULL REFERENCES public.clubs(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
  role_title VARCHAR(100),
  official_email VARCHAR(255),
  proof TEXT NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  review_note TEXT,
  reviewed_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  reviewed_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

-- One open request per user per club
CREATE UNIQUE INDEX IF NOT EXISTS uniq_club_claims_pending
  ON public.club_claims (club_id, user_id) WHERE status = 'pending';
CREATE INDEX IF NOT EXISTS idx_club_claims_status ON public.club_claims (status);
CREATE INDEX IF NOT EXISTS idx_club_claims_user ON public.club_claims (user_id);

-- RLS: users can see their own claims. All writes go through the API routes
-- (service role), which do the authorization checks.
ALTER TABLE public.club_claims ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Users can view own claims" ON public.club_claims;
CREATE POLICY "Users can view own claims" ON public.club_claims
  FOR SELECT TO authenticated
  USING (user_id = auth.uid());

-- Atomic approval. Only callable with the service role (the API route), and it
-- re-checks that the reviewer is an admin.
CREATE OR REPLACE FUNCTION public.approve_club_claim(
  p_claim_id UUID,
  p_admin_id UUID,
  p_note TEXT DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_claim public.club_claims%ROWTYPE;
  v_club public.clubs%ROWTYPE;
  v_has_owner BOOLEAN;
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = p_admin_id AND role = 'admin') THEN
    RAISE EXCEPTION 'Only admins can review claims';
  END IF;

  SELECT * INTO v_claim FROM public.club_claims WHERE id = p_claim_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Claim not found';
  END IF;
  IF v_claim.status <> 'pending' THEN
    RAISE EXCEPTION 'Claim was already reviewed';
  END IF;

  SELECT * INTO v_club FROM public.clubs WHERE id = v_claim.club_id FOR UPDATE;

  SELECT EXISTS (
    SELECT 1 FROM public.club_memberships WHERE club_id = v_claim.club_id AND is_owner = TRUE
  ) INTO v_has_owner;

  INSERT INTO public.club_memberships (user_id, club_id, role, is_owner, verified_via_pin)
  VALUES (v_claim.user_id, v_claim.club_id, 'admin', NOT v_has_owner, FALSE)
  ON CONFLICT (user_id, club_id)
  DO UPDATE SET role = 'admin',
                is_owner = public.club_memberships.is_owner OR EXCLUDED.is_owner;

  UPDATE public.clubs
  SET created_by = COALESCE(created_by, v_claim.user_id),
      contact_email = COALESCE(NULLIF(contact_email, ''), v_claim.official_email)
  WHERE id = v_claim.club_id;

  UPDATE public.users SET role = 'organizer' WHERE id = v_claim.user_id AND role = 'student';

  UPDATE public.club_claims
  SET status = 'approved', reviewed_by = p_admin_id, reviewed_at = NOW(), review_note = p_note
  WHERE id = p_claim_id;

  RETURN jsonb_build_object('claim_id', p_claim_id, 'club_id', v_claim.club_id, 'user_id', v_claim.user_id, 'owner', NOT v_has_owner);
END;
$$;

REVOKE ALL ON FUNCTION public.approve_club_claim(UUID, UUID, TEXT) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.approve_club_claim(UUID, UUID, TEXT) TO service_role;

-- To make someone a platform admin (run once, with their email):
--   UPDATE public.users SET role = 'admin' WHERE email = 'you@example.com';
