import { NextRequest, NextResponse } from "next/server"
import { supabaseAdmin } from "@/lib/supabase-admin"
import { getAuthedUser, isPlatformAdmin } from "@/lib/server-auth"

const db = () => supabaseAdmin as any
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/
const MAX_OPEN_CLAIMS = 3

/**
 * POST  { clubId, proof, officialEmail?, roleTitle? }  -> create a claim for the signed-in user
 * GET   ?scope=mine                                     -> the signed-in user's claims
 * GET   ?scope=pending                                  -> all pending claims (admins only)
 */
export async function POST(request: NextRequest) {
  const user = await getAuthedUser(request)
  if (!user) return NextResponse.json({ error: "Sign in to claim a club" }, { status: 401 })
  if (!supabaseAdmin) return NextResponse.json({ error: "Server not configured" }, { status: 500 })

  let body: any
  try {
    body = await request.json()
  } catch {
    return NextResponse.json({ error: "Invalid request" }, { status: 400 })
  }

  const clubId = typeof body.clubId === "string" ? body.clubId : ""
  const proof = typeof body.proof === "string" ? body.proof.trim() : ""
  const roleTitle = typeof body.roleTitle === "string" ? body.roleTitle.trim().slice(0, 100) : null
  const officialEmail = typeof body.officialEmail === "string" ? body.officialEmail.trim().toLowerCase() : ""

  if (!clubId) return NextResponse.json({ error: "Choose a club to claim" }, { status: 400 })
  if (proof.length < 20 || proof.length > 1000) {
    return NextResponse.json({ error: "Tell us how you're connected to the club (20 to 1000 characters)" }, { status: 400 })
  }
  if (officialEmail && !EMAIL_RE.test(officialEmail)) {
    return NextResponse.json({ error: "Enter a valid official club email" }, { status: 400 })
  }

  const { data: club } = await db().from("clubs").select("id, name, created_by").eq("id", clubId).maybeSingle()
  if (!club) return NextResponse.json({ error: "Club not found" }, { status: 404 })
  if (club.created_by) return NextResponse.json({ error: "This club already has an organizer" }, { status: 409 })

  const { count } = await db()
    .from("club_claims")
    .select("id", { count: "exact", head: true })
    .eq("user_id", user.id)
    .eq("status", "pending")
  if ((count ?? 0) >= MAX_OPEN_CLAIMS) {
    return NextResponse.json({ error: `You can have at most ${MAX_OPEN_CLAIMS} open claims. Wait for a review first.` }, { status: 429 })
  }

  const { data, error } = await db()
    .from("club_claims")
    .insert({
      club_id: clubId,
      user_id: user.id,
      proof,
      role_title: roleTitle || null,
      official_email: officialEmail || null,
    })
    .select("id, status, created_at")
    .single()

  if (error) {
    if (error.code === "23505") return NextResponse.json({ error: "You already have a pending claim for this club" }, { status: 409 })
    if (error.code === "23503") return NextResponse.json({ error: "Your profile isn't set up yet. Sign out and back in, then try again." }, { status: 409 })
    console.error("club-claims insert failed:", error.message)
    return NextResponse.json({ error: "Couldn't submit your claim. Try again." }, { status: 500 })
  }

  return NextResponse.json({ success: true, claim: data }, { status: 201 })
}

export async function GET(request: NextRequest) {
  const user = await getAuthedUser(request)
  if (!user) return NextResponse.json({ error: "Sign in first" }, { status: 401 })
  if (!supabaseAdmin) return NextResponse.json({ error: "Server not configured" }, { status: 500 })

  const scope = new URL(request.url).searchParams.get("scope") || "mine"

  if (scope === "pending") {
    if (!(await isPlatformAdmin(user.id))) return NextResponse.json({ error: "Admins only" }, { status: 403 })
    const { data, error } = await db()
      .from("club_claims")
      .select("id, club_id, user_id, role_title, official_email, proof, status, created_at, club:clubs(id, name, college, category), claimant:users!club_claims_user_id_fkey(id, full_name, email, college, branch)")
      .eq("status", "pending")
      .order("created_at", { ascending: true })
    if (error) return NextResponse.json({ error: error.message }, { status: 500 })
    return NextResponse.json({ claims: data || [] })
  }

  const { data, error } = await db()
    .from("club_claims")
    .select("id, club_id, status, review_note, created_at, reviewed_at, club:clubs(id, name)")
    .eq("user_id", user.id)
    .order("created_at", { ascending: false })
  if (error) return NextResponse.json({ error: error.message }, { status: 500 })
  return NextResponse.json({ claims: data || [] })
}
