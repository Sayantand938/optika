import { useEffect, useRef, useState } from 'react'
import { Plus } from 'lucide-react'
import { inputFieldSurface } from '../theme/surfaces'
import type { Customer } from '../types'

interface CustomerComboboxProps {
  customers: Customer[]
  value: string // selected customer id, '' = none
  onChange: (id: string) => void
  /** Called with the current search text when the user picks "create new". */
  onCreateNew: (query: string) => void
  disabled?: boolean
  placeholder?: string
}

const inputClass = `w-full ${inputFieldSurface} px-3 py-2.5 text-white`

// Searchable customer picker: type to filter by name/phone, keyboard
// navigation, and a "create new customer" row when nothing matches.
export function CustomerCombobox({
  customers,
  value,
  onChange,
  onCreateNew,
  disabled,
  placeholder,
}: CustomerComboboxProps) {
  const selected = customers.find((c) => c.id === value)
  const [query, setQuery] = useState('')
  const [open, setOpen] = useState(false)
  const [highlight, setHighlight] = useState(0)
  const rootRef = useRef<HTMLDivElement>(null)

  // External selection changes (e.g. prefill after creating a customer)
  // clear any stale search text — adjusted during render, not in an effect.
  const [lastValue, setLastValue] = useState(value)
  if (lastValue !== value) {
    setLastValue(value)
    setQuery('')
  }

  // Close the dropdown on outside clicks.
  useEffect(() => {
    if (!open) return
    function onDocClick(e: MouseEvent) {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false)
        setQuery('')
      }
    }
    document.addEventListener('mousedown', onDocClick)
    return () => document.removeEventListener('mousedown', onDocClick)
  }, [open])

  const q = query.trim().toLowerCase()
  const matches = q
    ? customers.filter(
        (c) =>
          `${c.firstName} ${c.lastName}`.toLowerCase().includes(q) ||
          c.phone1.toLowerCase().includes(q),
      )
    : customers
  const showCreate = q.length > 0 && matches.length === 0
  const rowCount = matches.length + (showCreate ? 1 : 0)

  function choose(id: string) {
    onChange(id)
    setQuery('')
    setOpen(false)
  }

  function createNew() {
    onCreateNew(query.trim())
    setQuery('')
    setOpen(false)
  }

  function handleKeyDown(e: React.KeyboardEvent) {
    if (e.key === 'ArrowDown') {
      e.preventDefault()
      setOpen(true)
      setHighlight((h) => Math.min(h + 1, rowCount - 1))
    } else if (e.key === 'ArrowUp') {
      e.preventDefault()
      setHighlight((h) => Math.max(h - 1, 0))
    } else if (e.key === 'Enter') {
      // Never submit the surrounding form from inside the combobox.
      e.preventDefault()
      if (!open) {
        setOpen(true)
        return
      }
      if (highlight < matches.length) choose(matches[highlight].id)
      else if (showCreate) createNew()
    } else if (e.key === 'Escape') {
      setOpen(false)
      setQuery('')
    }
  }

  return (
    <div ref={rootRef} className="relative">
      <input
        value={
          open
            ? query
            : selected
              ? `${selected.firstName} ${selected.lastName}`
              : ''
        }
        onChange={(e) => {
          setQuery(e.target.value)
          setOpen(true)
          setHighlight(0)
        }}
        onFocus={() => {
          setOpen(true)
          setQuery('')
          setHighlight(0)
        }}
        onKeyDown={handleKeyDown}
        disabled={disabled}
        placeholder={placeholder ?? 'Search customers…'}
        className={inputClass}
        role="combobox"
        aria-expanded={open}
        aria-autocomplete="list"
      />
      {open && (
        <ul className="absolute z-20 mt-1 w-full max-h-64 overflow-y-auto rounded-lg bg-navy-900 border border-navy-700 shadow-lg shadow-black/60">
          {matches.map((c, i) => (
            <li key={c.id}>
              <button
                type="button"
                onClick={() => choose(c.id)}
                onMouseEnter={() => setHighlight(i)}
                className={`w-full text-left px-3 py-2 text-sm ${
                  i === highlight
                    ? 'bg-navy-800 text-white'
                    : 'text-neutral-300'
                }`}
              >
                {c.firstName} {c.lastName}{' '}
                <span className="text-neutral-500">— {c.phone1}</span>
              </button>
            </li>
          ))}
          {showCreate && (
            <li>
              <button
                type="button"
                onClick={createNew}
                onMouseEnter={() => setHighlight(matches.length)}
                className={`w-full text-left px-3 py-2 text-sm flex items-center gap-2 ${
                  highlight === matches.length
                    ? 'bg-navy-800 text-white'
                    : 'text-neutral-300'
                }`}
              >
                <Plus className="w-4 h-4" />
                Create new customer “{query.trim()}”
              </button>
            </li>
          )}
          {matches.length === 0 && !showCreate && (
            <li className="px-3 py-2 text-sm text-neutral-500">
              No customers yet — type a name to create one
            </li>
          )}
        </ul>
      )}
    </div>
  )
}
