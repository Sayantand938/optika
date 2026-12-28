import { useEffect, useState } from 'react'
import { ChevronDown, ChevronRight } from 'lucide-react'
import {
  DROPDOWN_DISPLAY_NAMES,
  DROPDOWN_KEYS,
  defaultLabels,
} from '../dropdowns'
import { useDropdownStore } from '../stores/useDropdownStore'
import { cardShadow } from '../theme/surfaces'
import { DropdownOptionList } from './DropdownOptionList'

/** Settings → Dropdowns: the 14 managed option lists as an accordion.
 *  Until the managed lists load (or if the load fails), the catalog
 *  defaults are shown so the section is never empty. */
export function DropdownManager() {
  const groups = useDropdownStore((s) => s.groups)
  const load = useDropdownStore((s) => s.load)
  const loading = useDropdownStore((s) => s.loading)
  const error = useDropdownStore((s) => s.error)
  const [openKey, setOpenKey] = useState<string | null>(null)

  useEffect(() => {
    void load()
  }, [load])

  return (
    <div className="flex flex-col gap-2">
      {DROPDOWN_KEYS.map((key) => {
        const managed = groups.find((g) => g.key === key)
        const labels = managed ? managed.labels : defaultLabels(key)
        const open = openKey === key
        return (
          <div
            key={key}
            className={`rounded-xl bg-navy-900 ${cardShadow} overflow-hidden`}
          >
            <button
              type="button"
              onClick={() => setOpenKey(open ? null : key)}
              aria-expanded={open}
              className="w-full flex items-center gap-3 px-4 py-3 text-left hover:bg-white/[0.04] transition-colors"
            >
              {open ? (
                <ChevronDown className="w-4 h-4 text-neutral-500" />
              ) : (
                <ChevronRight className="w-4 h-4 text-neutral-500" />
              )}
              <span className="text-white font-medium">
                {DROPDOWN_DISPLAY_NAMES[key]}
              </span>
              <span className="ml-auto text-caption text-neutral-500">
                {labels.length} option{labels.length === 1 ? '' : 's'}
              </span>
            </button>
            {open && (
              <DropdownOptionList
                dropdownKey={key}
                displayName={DROPDOWN_DISPLAY_NAMES[key]}
                labels={labels}
              />
            )}
          </div>
        )
      })}
      {loading && (
        <p className="text-neutral-500 text-caption">Loading options…</p>
      )}
      {error && <p className="text-sm text-red-400">{error}</p>}
    </div>
  )
}
