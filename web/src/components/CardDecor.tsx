// Decorative geometric SVG for the preview hero cards: tight concentric
// lens rings rising from the bottom-right corner — a Fresnel-lens pattern
// in pure geometry. The rings are sharp at their origin (the bottom-right
// corner) and fade out toward the left edge of the card via a luminance
// mask, so the pattern smudges away on the outskirts instead of ending
// abruptly.
//
// Purely decorative: aria-hidden, pointer-events-none, and very low
// opacity so the content stays primary.
//
// Usage: the parent card must be `relative overflow-hidden`, and the
// content siblings carry `relative` so they paint above the rings.

const RING_RADII = [25, 50, 75, 100, 125, 150, 175, 200, 225, 250, 275, 300, 325, 350, 375, 400]

export function CardDecor() {
  return (
    <svg
      aria-hidden="true"
      className="pointer-events-none absolute inset-0 h-full w-full"
      viewBox="0 0 400 400"
      preserveAspectRatio="xMaxYMax slice"
      fill="none"
    >
      <defs>
        {/* Horizontal fade: white (visible) at the right/origin edge,
            black (hidden) at the left edge. Fully sharp for the first
            45%, then ramps to nothing at the left. */}
        <linearGradient
          id="card-decor-fade"
          gradientUnits="userSpaceOnUse"
          x1="400"
          y1="0"
          x2="0"
          y2="0"
        >
          <stop offset="0" stopColor="#ffffff" />
          <stop offset="0.45" stopColor="#ffffff" />
          <stop offset="1" stopColor="#000000" />
        </linearGradient>
        <mask
          id="card-decor-mask"
          maskUnits="userSpaceOnUse"
          x="0"
          y="0"
          width="400"
          height="400"
        >
          <rect
            x="0"
            y="0"
            width="400"
            height="400"
            fill="url(#card-decor-fade)"
          />
        </mask>
      </defs>
      <g mask="url(#card-decor-mask)">
        <g stroke="#ffffff" strokeOpacity="0.05">
          {RING_RADII.map((r) => (
            <circle
              key={r}
              cx="400"
              cy="400"
              r={r}
              strokeDasharray={r === 200 ? '3 9' : undefined}
            />
          ))}
        </g>
        <circle cx="400" cy="400" r="12" fill="#ffffff" fillOpacity="0.05" />
      </g>
    </svg>
  )
}
