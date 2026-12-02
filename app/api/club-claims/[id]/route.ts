import { NextRequest, NextResponse } from "next/server"
import { supabaseAdmin } from "@/lib/supabase-admin"
import { getAuthedUser, isPlatformAdmin } from "@/lib/server-auth"

const db = () => supabaseAdmin as any

/** PATCH { action: 'approve' | 'reject', note? } -- platform admins only. */
export async function PATCH(request: NextRequest, { params }: { params: { id: string } }) {
  const user = await getAuthedUser(request)
  if (!user) return NextResponse.json({ error: "Sign in first" }, { status: 401 })
  if (!supabaseAdmin) return NextResponse.json({ error: "Server not configured" }, { status: 500 })
  if (!(await isPlatformAdmin(user.id))) return NextResponse.json({ error: "Admins only" }, { status: 403 })

  let body: any
  try {
    body = await request.json()
  } catch {
    return NextResponse.json({ error: "Invalid request" }, { status: 400 })
  }
  const action = body.action
  const note = typeof body.note === "string" ? body.note.trim().slice(0, 500) : null
  if (action !== "approve" && action !== "reject") {
    return NextResponse.json({ error: "action must be approve or reject" }, { status: 400 })
  }

  if (action === "approve") {
    const { data, error } = await db().rpc("approve_club_claim", {
      p_claim_id: params.id,
      p_admin_id: user.id,
      p_note: note,
    })
    if (error) {
      const status = /already reviewed/i.test(error.message) ? 409 : /not found/i.test(error.message) ? 404 : 400
      return NextResponse.json({ error: error.message }, { status })
    }
    return NextResponse.json({ success: true, result: data })
  }

  const { data, error } = await db()
    .from("club_claims")
    .update({ status: "rejected", reviewed_by: user.id, reviewed_at: new Date().toISOString(), review_note: note })
    .eq("id", params.id)
    .eq("status", "pending")
    .select("id")
    .maybeSingle()
  if (error) return NextResponse.json({ error: error.message }, { status: 500 })
  if (!data) return NextResponse.json({ error: "Claim not found or already reviewed" }, { status: 404 })
  return NextResponse.json({ success: true })
}
