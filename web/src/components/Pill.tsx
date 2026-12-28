// Shared pill/chip styling on navy surfaces. `strong` = navy-700 background
// with white text, `subtle` = translucent white over the navy background —
// the same tones as the frame/lens category chips in the tables. Kept
// generic so the role badge and the customer age-group pill share one
// definition (AGENTS.md Rule 4: one component per file).

import { chipStrongSurface, chipSubtleSurface } from '../theme/surfaces'

interface PillProps {
  label: string
  variant?: 'strong' | 'subtle'
}

export function Pill({ label, variant = 'subtle' }: PillProps) {
  return (
    <span
      className={`inline-flex px-2.5 py-0.5 rounded-full text-xs font-medium ${
        variant === 'strong'
          ? chipStrongSurface
          : chipSubtleSurface
      }`}
    >
      {label}
    </span>
  )
}
