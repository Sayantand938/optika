import { useEffect, useRef, useState } from 'react'
import { MoreVertical, Pencil, Trash2 } from 'lucide-react'

interface KebabMenuProps {
  onEdit?: () => void
  onDelete: () => void
}

// Vertical three-dot menu with optional Edit / Delete actions (prefix
// icons). Elevated dropdown, closes on outside click or selection.
// Delete carries the semantic destructive red; everything else stays slate/cyan.
export function KebabMenu({ onEdit, onDelete }: KebabMenuProps) {
  const [open, setOpen] = useState(false)
  const ref = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!open) return
    function handleOutsideClick(e: MouseEvent) {
      if (ref.current && !ref.current.contains(e.target as Node)) {
        setOpen(false)
      }
    }
    document.addEventListener('mousedown', handleOutsideClick)
    return () => document.removeEventListener('mousedown', handleOutsideClick)
  }, [open])

  const baseItem =
    'w-full flex items-center gap-3 px-4 py-2.5 text-sm transition-colors'

  return (
    <div className="relative" ref={ref}>
      <button
        type="button"
        onClick={() => setOpen((o) => !o)}
        aria-label="More actions"
        aria-expanded={open}
        className="p-2 rounded-lg text-neutral-400 hover:bg-navy-800 hover:text-neutral-200 transition-colors"
      >
        <MoreVertical className="w-5 h-5" />
      </button>

      {open && (
        <div className="absolute right-0 top-full mt-1 w-44 rounded-lg bg-navy-900 border border-navy-700 shadow-lg shadow-black/50 py-1 z-20">
          {onEdit && (
            <button
              type="button"
              onClick={() => {
                setOpen(false)
                onEdit()
              }}
              className={`${baseItem} text-neutral-200 hover:bg-navy-700`}
            >
              <Pencil className="w-4 h-4" />
              Edit
            </button>
          )}
          <button
            type="button"
            onClick={() => {
              setOpen(false)
              onDelete()
            }}
            className={`${baseItem} text-red-400 hover:bg-red-500/10`}
          >
            <Trash2 className="w-4 h-4" />
            Delete
          </button>
        </div>
      )}
    </div>
  )
}
