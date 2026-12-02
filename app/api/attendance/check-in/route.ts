import { NextRequest, NextResponse } from "next/server"
import { supabaseAdmin } from "@/lib/supabase-admin"
import { getAuthedUser, isPlatformAdmin } from "@/lib/server-auth"
import { parseCode } from "@/lib/attendance-token"

const db = () => supabaseAdmin as any
const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i

type Fail = "invalid_code" | "outdated_code" | "not_registered" | "cancelled" | "waitlisted" | "forbidden" | "event_closed" | "wrong_event"

const MESSAGES: Record<Fail, string> = {
  invalid_code: "That isn't a valid Clunite ticket.",
  outdated_code: "This is an old QR code. Ask the student to open their QR page again.",
  not_registered: "This student isn't registered for this event.",
  cancelled: "This registration was cancelled.",
  waitlisted: "This student is on the waitlist, not registered.",
  forbidden: "You can't check people in for this event.",
  event_closed: "This event is cancelled or still a draft.",
  wrong_event: "This ticket is for a different event.",
}

function fail(code: Fail, status: number) {
  return NextResponse.json({ ok: false, code, error: MESSAGES[code] }, { status })
}

/** Event creator, a club admin or moderator, or a platform admin. */
async function canManageEvent(userId: string, event: { created_by: string | null; club_id: string | null }) {
  if (event.created_by && event.created_by === userId) return true
  if (event.club_id) {
    const { data } = await db()
      .from("club_memberships")
      .select("role")
      .eq("club_id", event.club_id)
      .eq("user_id", userId)
      .in("role", ["admin", "moderator"])
      .limit(1)
    if (data && data.length) return true
  }
  return isPlatformAdmin(userId)
}

/**
 * POST { eventId, code } -> marks the matching registration as attended.
 *   200 { ok:true, result:"checked_in" | "already_checked_in", name, teamName, teamSize }
 *   4xx { ok:false, code, error }
 * The caller must be allowed to manage the event; the code must carry a valid signature.
 */
export async function POST(request: NextRequest) {
  const user = await getAuthedUser(request)
  if (!user) return NextResponse.json({ ok: false, error: "Sign in first" }, { status: 401 })
  if (!supabaseAdmin) return NextResponse.json({ ok: false, error: "Server not configured" }, { status: 500 })

  let body: any
  try {
    body = await request.json()
  } catch {
    return NextResponse.json({ ok: false, error: "Invalid request" }, { status: 400 })
  }
  const eventId = typeof body.eventId === "string" ? body.eventId : ""
  const code = typeof body.code === "string" ? body.code : ""
  if (!UUID_RE.test(eventId) || !code || code.length > 200) {
    return NextResponse.json({ ok: false, error: "Invalid request" }, { status: 400 })
  }

  const { data: event } = await db()
    .from("events")
    .select("id, title, status, club_id, created_by")
    .eq("id", eventId)
    .maybeSingle()
  if (!event) return NextResponse.json({ ok: false, error: "Event not found" }, { status: 404 })
  if (!(await canManageEvent(user.id, event))) return fail("forbidden", 403)
  if (event.status === "cancelled" || event.status === "draft") return fail("event_closed", 409)

  const parsed = parseCode(code)
  if (!parsed.ok) return fail(parsed.reason === "outdated" ? "outdated_code" : "invalid_code", 400)

  let query = db()
    .from("event_registrations")
    .select("id, event_id, user_id, status, team_name, registration_data, user:users(full_name)")
  query = parsed.kind === "r" ? query.eq("id", parsed.id) : query.eq("user_id", parsed.id).eq("event_id", eventId)
  const { data: rows } = await query.limit(1)
  const reg = rows && rows[0]
  if (!reg) return fail("not_registered", 404)
  if (reg.event_id !== eventId) return fail("wrong_event", 409)

  const members: any[] = Array.isArray(reg.registration_data?.team_members) ? reg.registration_data.team_members : []
  const name: string =
    reg.user?.full_name || reg.registration_data?.participant_details?.name || members[0]?.name || "Participant"
  const summary = { name, teamName: reg.team_name || null, teamSize: members.length || 1, registrationId: reg.id }

  if (reg.status === "cancelled") return fail("cancelled", 409)
  if (reg.status === "waitlisted") return fail("waitlisted", 409)
  if (reg.status === "attended") return NextResponse.json({ ok: true, result: "already_checked_in", ...summary })

  // Only flip registered -> attended; if two scanners race, the loser sees "already checked in".
  const { data: updated, error } = await db()
    .from("event_registrations")
    .update({ status: "attended" })
    .eq("id", reg.id)
    .eq("status", "registered")
    .select("id")
  if (error) return NextResponse.json({ ok: false, error: "Couldn't save the check-in. Try again." }, { status: 500 })
  if (!updated || updated.length === 0) {
    return NextResponse.json({ ok: true, result: "already_checked_in", ...summary })
  }
  return NextResponse.json({ ok: true, result: "checked_in", ...summary })
}
