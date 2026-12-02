/**
 * Generated event banners.
 *
 * Events without an uploaded image (all seeded events, and any organizer who
 * skips the banner) get a deterministic SVG banner instead of the generic
 * /placeholder.svg: colour comes from the event category, the motif from the
 * event type, and a small variation from the title so neighbouring cards differ.
 * Pure geometry, no text, no external requests, so nothing to license or escape.
 */

export type Palette = { from: string; to: string; accent: string }

export const PALETTES: Record<string, Palette> = {
  technology: { from: "#4338ca", to: "#7c3aed", accent: "#c4b5fd" },
  engineering: { from: "#0f172a", to: "#1d4ed8", accent: "#93c5fd" },
  cultural: { from: "#be185d", to: "#ea580c", accent: "#fdba74" },
  sports: { from: "#047857", to: "#0e7490", accent: "#6ee7b7" },
  business: { from: "#b45309", to: "#a16207", accent: "#fde68a" },
  research: { from: "#0e7490", to: "#1d4ed8", accent: "#a5f3fc" },
  design: { from: "#a21caf", to: "#db2777", accent: "#f5d0fe" },
  social: { from: "#15803d", to: "#0f766e", accent: "#bbf7d0" },
}

const DEFAULT_PALETTE: Palette = { from: "#334155", to: "#4f46e5", accent: "#c7d2fe" }

export function hash(input: string): number {
  let h = 2166136261
  for (let i = 0; i < input.length; i++) {
    h ^= input.charCodeAt(i)
    h = Math.imul(h, 16777619)
  }
  return h >>> 0
}

export function motif(type: string, accent: string, seed: number): string {
  const o = (seed % 5) * 14
  switch (type) {
    case "competition":
    case "hackathon": {
      const cx = 560 + (seed % 120)
      return [60, 110, 160, 210, 260]
        .map((r, i) => `<circle cx="${cx}" cy="${120 + o}" r="${r}" fill="none" stroke="${accent}" stroke-opacity="${0.35 - i * 0.05}" stroke-width="2"/>`)
        .join("")
    }
    case "workshop":
    case "seminar":
    case "conference": {
      let dots = ""
      for (let x = 0; x < 14; x++)
        for (let y = 0; y < 7; y++)
          dots += `<circle cx="${48 + x * 56 + o / 4}" cy="${50 + y * 56}" r="5" fill="${accent}" fill-opacity="0.6"/>`
      return dots
    }
    case "cultural":
      return [0, 1, 2, 3]
        .map((i) => `<path d="M-20 ${300 - i * 40 - o} Q 200 ${180 - i * 40} 420 ${300 - i * 40} T 820 ${260 - i * 40}" fill="none" stroke="${accent}" stroke-opacity="${0.45 - i * 0.08}" stroke-width="3"/>`)
        .join("")
    case "sports":
      return [0, 1, 2, 3, 4, 5, 6]
        .map((i) => `<rect x="${-100 + i * 150 + o}" y="-40" width="40" height="560" fill="${accent}" fill-opacity="0.16" transform="rotate(22 400 200)"/>`)
        .join("")
    default:
      return `<circle cx="${620 + o}" cy="90" r="130" fill="${accent}" fill-opacity="0.18"/><circle cx="${150 - o}" cy="330" r="90" fill="${accent}" fill-opacity="0.14"/>`
  }
}

export function generateEventBanner(event: { title?: string | null; category?: string | null; type?: string | null }): string {
  const palette = PALETTES[(event.category || "").toLowerCase()] || DEFAULT_PALETTE
  const seed = hash(`${event.title || ""}|${event.category || ""}`)
  const svg =
    `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 400" preserveAspectRatio="xMidYMid slice">` +
    `<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="${palette.from}"/><stop offset="1" stop-color="${palette.to}"/></linearGradient></defs>` +
    `<rect width="800" height="400" fill="url(#g)"/>` +
    motif((event.type || "").toLowerCase(), palette.accent, seed) +
    `</svg>`
  return `data:image/svg+xml;charset=utf-8,${encodeURIComponent(svg)}`
}

/** Uploaded image if present, otherwise a generated banner. */
export function getEventImage(event: { image_url?: string | null; title?: string | null; category?: string | null; type?: string | null }): string {
  return event.image_url || generateEventBanner(event)
}
