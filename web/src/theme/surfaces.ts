// Surface recipes for the Optika design — single source of truth on
// the React side. Colors live in web/src/index.css (@theme block plus
// the [data-theme='...'] override blocks, AGENTS.md Rule 15); the
// recipes combining them live here. Components compose these constants
// instead of repeating raw class strings, so a theme change is a
// one-file edit. The Flutter port reads the same recipes (colors are
// generated into app/lib/theme/app_tokens.dart by
// app/tool/generate_app_tokens.dart).

/** Card gradient shared by cards, tables, and the search-bar wrapper. */
export const cardGradient =
  'bg-linear-to-br from-navy-950 via-navy-900 to-navy-800'

/** Accent gradient: primary buttons and the active nav pill. */
export const accentGradient = 'bg-linear-to-br from-accent-from to-accent-to'

/** Elevation for cards and tables (compose with cardGradient). */
export const cardShadow = 'shadow-lg shadow-black/50'

/** Table header band — translucent white over the navy gradient.
 *  Also the search-bar input overlay (same recipe). */
export const tableHeaderBand = 'bg-white/[0.07]'

/** Alternating table row stripe. */
export const tableRowStripe = 'even:bg-white/[0.03]'

/** Table row hover. */
export const tableRowHover = 'hover:bg-white/[0.08]'

/** Strong chip on navy surfaces (Ophthalmologist, Sunglass, Progressive). */
export const chipStrongSurface = 'bg-navy-700 text-white'

/** Subtle chip on navy surfaces (Optometrist, Frame, draft orders). */
export const chipSubtleSurface = 'bg-white/10 text-neutral-300'

/** Form input on the black page background — flat field with a subtle
 *  border and a white focus ring. */
export const inputFieldSurface =
  'bg-neutral-900 rounded-lg border border-neutral-800 focus:outline-none focus:ring-2 focus:ring-white/50 transition-colors'

/** Primary action button (compose with padding classes). */
export const primaryButtonSurface = `${accentGradient} text-on-accent font-medium shadow-md shadow-black/50 hover:opacity-90 transition-opacity`

/** Secondary button on the black page background. */
export const secondaryButtonSurface =
  'bg-navy-800 text-neutral-200 shadow-md shadow-black/40 hover:bg-navy-700 transition-colors'

/** Mobile list card (below md) — replaces table rows on small screens.
 *  Borderless + elevated, same recipe as the desktop cards
 *  (cardGradient + cardShadow). Clickable cards compose
 *  `w-full text-left cursor-pointer active:opacity-70` — a background-color
 *  press state would not show through the gradient. */
export const mobileCardSurface =
  `${cardGradient} ${cardShadow} rounded-xl p-4 transition`
