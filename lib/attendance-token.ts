import { createHash, createHmac, timingSafeEqual } from "crypto"

/**
 * Signed attendance codes.
 *
 * A ticket QR used to be the plain text `clunite:reg:<registration id>`, which anyone who could read a
 * registration ID (the API is open) could forge. Codes are now
 *   clunite:v1:r:<registration id>.<signature>   (event ticket)
 *   clunite:v1:u:<user id>.<signature>           (profile badge)
 * where the signature is an HMAC only the server can produce. Server-side only (uses node crypto).
 */

const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const PREFIX = "clunite:v1:"

export type CodeKind = "r" | "u"

function secret(): Buffer {
  const base = process.env.ATTENDANCE_QR_SECRET || process.env.SUPABASE_SERVICE_ROLE_KEY
  if (!base) throw new Error("No signing secret configured")
  return createHash("sha256").update(`clunite-attendance-qr:${base}`).digest()
}

function sign(kind: CodeKind, id: string): string {
  return createHmac("sha256", secret()).update(`${kind}:${id.toLowerCase()}`).digest("base64url").slice(0, 22)
}

export function makeCode(kind: CodeKind, id: string): string {
  if (!UUID_RE.test(id)) throw new Error("Invalid id")
  return `${PREFIX}${kind}:${id.toLowerCase()}.${sign(kind, id)}`
}

export type ParsedCode =
  | { ok: true; kind: CodeKind; id: string }
  | { ok: false; reason: "outdated" | "invalid" }

export function parseCode(raw: string): ParsedCode {
  const text = (raw || "").trim()
  if (text.startsWith("clunite:reg:") || text.startsWith("clunite:profile:")) return { ok: false, reason: "outdated" }
  if (!text.startsWith(PREFIX)) return { ok: false, reason: "invalid" }

  const m = /^clunite:v1:([ru]):([0-9a-f-]{36})\.([A-Za-z0-9_-]{22})$/i.exec(text)
  if (!m) return { ok: false, reason: "invalid" }
  const kind = m[1].toLowerCase() as CodeKind
  const id = m[2].toLowerCase()
  if (!UUID_RE.test(id)) return { ok: false, reason: "invalid" }

  const expected = Buffer.from(sign(kind, id))
  const given = Buffer.from(m[3])
  if (expected.length !== given.length || !timingSafeEqual(expected, given)) return { ok: false, reason: "invalid" }
  return { ok: true, kind, id }
}
