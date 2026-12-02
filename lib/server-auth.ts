import { cookies } from "next/headers"
import { createServerClient } from "@supabase/ssr"
import type { NextRequest } from "next/server"
import { supabaseAdmin } from "@/lib/supabase-admin"

export interface AuthedUser {
  id: string
  email: string | null
}

/**
 * Who is calling this API route? Verifies the Supabase session with the auth
 * server (getUser, not getSession, so a forged cookie is rejected).
 * Reads the session cookie set by the browser client, and also accepts an
 * `Authorization: Bearer <access token>` header for non-browser callers.
 */
export async function getAuthedUser(request?: NextRequest): Promise<AuthedUser | null> {
  const bearer = request?.headers.get("authorization")?.replace(/^Bearer\s+/i, "")
  if (bearer && supabaseAdmin) {
    const { data, error } = await supabaseAdmin.auth.getUser(bearer)
    if (!error && data.user) return { id: data.user.id, email: data.user.email ?? null }
    return null
  }

  const store = cookies()
  const supabase = createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        get: (name: string) => store.get(name)?.value,
        set: () => {},
        remove: () => {},
      },
    }
  )
  const { data, error } = await supabase.auth.getUser()
  if (error || !data.user) return null
  return { id: data.user.id, email: data.user.email ?? null }
}

/** True if the user's row in public.users has role = 'admin'. */
export async function isPlatformAdmin(userId: string): Promise<boolean> {
  if (!supabaseAdmin) return false
  const { data } = await supabaseAdmin.from("users").select("role").eq("id", userId).maybeSingle()
  return data?.role === "admin"
}
