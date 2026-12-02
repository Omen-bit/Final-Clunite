/**
 * Generated club visuals: two-letter monograms (so "EESA WCE" and "EESA ADCET"
 * don't both show "E") and fallback banners for clubs without an uploaded one.
 * Reuses the palettes and motifs from event-banner.ts.
 */
import { PALETTES, hash, motif, type Palette } from "./event-banner"

const SKIP = new Set(["of", "the", "and", "on", "for", "club", "association", "society", "students", "student", "cell"])

/** Up to two uppercase letters: first letters of the first two significant words, else the first two letters. */
export function getClubInitials(name?: string | null): string {
  const clean = (name || "").replace(/\(.*?\)/g, " ").replace(/[^A-Za-z0-9\s]/g, " ")
  const words = clean.split(/\s+/).filter(Boolean)
  const significant = words.filter((w) => !SKIP.has(w.toLowerCase()))
  const pool = significant.length ? significant : words
  if (pool.length >= 2) return (pool[0][0] + pool[1][0]).toUpperCase()
  if (pool.length === 1) return pool[0].slice(0, 2).toUpperCase()
  return "?"
}

const CATEGORY_TO_PALETTE: Record<string, string> = {
  technical: "technology",
  cultural: "cultural",
  sports: "sports",
  literary: "design",
  "social service": "social",
  entrepreneurship: "business",
  arts: "design",
  music: "cultural",
  dance: "cultural",
  drama: "cultural",
}

const CATEGORY_TO_MOTIF: Record<string, string> = {
  technical: "competition",
  cultural: "cultural",
  sports: "sports",
  literary: "seminar",
  entrepreneurship: "workshop",
}

export function generateClubBanner(club: { id?: string | null; name?: string | null; category?: string | null }): string {
  const cat = (club.category || "").toLowerCase()
  const seed = hash(`${club.id || ""}|${club.name || ""}`)
  // Most seeded clubs are "Technical"; rotate through related palettes so a page of them isn't one flat colour.
  const TECH_VARIANTS = ["technology", "engineering", "research", "design"]
  const key = cat === "technical" ? TECH_VARIANTS[seed % TECH_VARIANTS.length] : CATEGORY_TO_PALETTE[cat] || ""
  const palette: Palette = PALETTES[key] || { from: "#334155", to: "#4f46e5", accent: "#c7d2fe" }
  const svg =
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 400" preserveAspectRatio="xMidYMid slice">` +
    `<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${palette.from}"/><stop offset="1" stop-color="${palette.to}"/></linearGradient></defs>` +
    `<rect width="800" height="400" fill="url(#g)"/>` +
    motif(CATEGORY_TO_MOTIF[cat] || "", palette.accent, seed) +
    `</svg>`
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`
}

/** Uploaded banner if present, otherwise a generated one. */
export function getClubBanner(club: { banner_url?: string | null; id?: string | null; name?: string | null; category?: string | null }): string {
  return club.banner_url || generateClubBanner(club)
}
