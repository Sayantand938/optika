import { Search } from 'lucide-react'

interface SearchBarProps {
  value: string
  onChange: (value: string) => void
  placeholder?: string
}

export function SearchBar({ value, onChange, placeholder = 'Search...' }: SearchBarProps) {
  // Flat raised-surface tone (--color-surface #13151c) with a subtle
  // border — sits between the navy-950 page and the navy gradient table.
  // White focus ring matches the form inputs (inputFieldSurface recipe).
  return (
    <div className="relative rounded-xl bg-surface border border-neutral-800">
      <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-5 h-5 text-neutral-500" />
      <input
        type="text"
        value={value}
        onChange={(e) => onChange(e.target.value)}
        placeholder={placeholder}
        className="w-full pl-10 pr-4 py-2.5 bg-transparent rounded-lg text-white placeholder-neutral-500 focus:outline-none focus:ring-2 focus:ring-white/50 transition-colors"
      />
    </div>
  )
}
