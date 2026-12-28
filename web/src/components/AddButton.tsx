import { Plus } from 'lucide-react'

import { navyAccentGradient } from '../theme/surfaces'

interface AddButtonProps {
  onClick: () => void
  label: string
}

// Square action button (not round) — stretches to the search bar's
// height and keeps a 1:1 aspect ratio. Elevated, no border.
export function AddButton({ onClick, label }: AddButtonProps) {
  return (
    <button
      type="button"
      onClick={onClick}
      title={label}
      aria-label={label}
      className={`aspect-square shrink-0 flex items-center justify-center ${navyAccentGradient} text-white rounded-lg shadow-lg shadow-black/50 hover:opacity-90 transition-opacity`}
    >
      <Plus className="w-5 h-5" />
    </button>
  )
}
