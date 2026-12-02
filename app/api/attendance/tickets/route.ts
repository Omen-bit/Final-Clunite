import { NextRequest, NextResponse } from "next/server"
import { supabaseAdmin } from "@/lib/supabase-admin"
import { getAuthedUser } from "@/lib/server-auth"
import { makeCode } from "@/lib/attendance-token"

/**
 * GET -> the signed QR codes for the signed-in student:
 *   { profile: "<code>", tickets: { "<registration id>": "<code>", ... } }
 * Only the caller's own registrations are included.
 */
export async function GET(request: NextRequest) {
  const user = await getAuthedUser(request)
  if (!user) return NextResponse.json({ error: "Sign in first" }, { status: 401 })
  if (!supabaseAdmin) return NextResponse.json({ error: "Server not configured" }, { status: 500 })

  const { data, error } = await (supabaseAdmin as any)
    .from("event_registrations")
    .select("id")
    .eq("user_id", user.id)
    .neq("status", "cancelled")
  if (error) return NextResponse.json({ error: "Couldn't load your tickets" }, { status: 500 })

  const tickets: Record<string, string> = {}
  for (const r of data || []) tickets[r.id] = makeCode("r", r.id)
  return NextResponse.json(
    { profile: makeCode("u", user.id), tickets },
    { headers: { "Cache-Control": "no-store" } }
  )
}
