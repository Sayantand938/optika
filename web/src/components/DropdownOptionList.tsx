import { useEffect, useState } from 'react'
import { Check, Pencil, Plus, Trash2, X } from 'lucide-react'
import { useDropdownStore } from '../stores/useDropdownStore'
import {
  inputFieldSurface,
  primaryButtonSurface,
} from '../theme/surfaces'

interface DropdownOptionListProps {
  dropdownKey: string
  displayName: string
  labels: string[]
}

type UsageMap = Record<string, Record<string, number> | null>

/** The expanded editor for one dropdown: add options, rename inline
 *  (cascades to existing records), and delete — blocked with the usage
 *  count while records still reference the label. */
export function DropdownOptionList({
  dropdownKey,
  displayName,
  labels,
}: DropdownOptionListProps) {
  const addOption = useDropdownStore((s) => s.addOption)
  const renameOption = useDropdownStore((s) => s.renameOption)
  const deleteOption = useDropdownStore((s) => s.deleteOption)
  const fetchUsage = useDropdownStore((s) => s.fetchUsage)

  const [usage, setUsage] = useState<UsageMap>({})
  const [renaming, setRenaming] = useState<string | null>(null)
  const [renameValue, setRenameValue] = useState('')
  const [newLabel, setNewLabel] = useState('')
  const [busy, setBusy] = useState(false)
  const [message, setMessage] = useState<{ ok: boolean; text: string } | null>(
    null,
  )

  // Per-column usage counts for every option (null = unknown, e.g.
  // before the migration is applied — deletes then surface the
  // server's error instead of being pre-blocked).
  useEffect(() => {
    let cancelled = false
    void Promise.all(
      labels.map(async (label) => {
        try {
          return [label, await fetchUsage(dropdownKey, label)] as const
        } catch {
          return [label, null] as const
        }
      }),
    ).then((entries) => {
      if (!cancelled) setUsage(Object.fromEntries(entries))
    })
    return () => {
      cancelled = true
    }
  }, [dropdownKey, labels, fetchUsage])

  const usageTotal = (label: string): number => {
    const counts = usage[label]
    if (!counts) return 0
    return Object.values(counts).reduce((sum, n) => sum + n, 0)
  }

  const usageDetail = (label: string): string => {
    const counts = usage[label]
    if (!counts) return ''
    return Object.entries(counts)
      .map(([column, n]) => `${column}: ${n}`)
      .join(', ')
  }

  async function run(action: () => Promise<void>, okText: string) {
    setBusy(true)
    setMessage(null)
    try {
      await action()
      setMessage({ ok: true, text: okText })
    } catch (e) {
      setMessage({
        ok: false,
        text: e instanceof Error ? e.message : 'Something went wrong',
      })
    } finally {
      setBusy(false)
    }
  }

  async function handleAdd() {
    const label = newLabel.trim()
    if (!label) return
    await run(async () => {
      await addOption(dropdownKey, label)
      setNewLabel('')
    }, `Added "${label}" to ${displayName}`)
  }

  async function handleRename(oldLabel: string) {
    const newLabelTrimmed = renameValue.trim()
    if (!newLabelTrimmed || newLabelTrimmed === oldLabel) {
      setRenaming(null)
      return
    }
    setBusy(true)
    setMessage(null)
    try {
      const updated = await renameOption(dropdownKey, oldLabel, newLabelTrimmed)
      setRenaming(null)
      setMessage({
        ok: true,
        text: `Renamed to "${newLabelTrimmed}" — ${updated} record${updated === 1 ? '' : 's'} updated`,
      })
    } catch (e) {
      setMessage({
        ok: false,
        text: e instanceof Error ? e.message : 'Rename failed',
      })
    } finally {
      setBusy(false)
    }
  }

  return (
    <div className="border-t border-white/[0.06] px-4 py-3 flex flex-col gap-2">
      {labels.map((label) => {
        const total = usageTotal(label)
        const editing = renaming === label
        return (
          <div key={label} className="flex flex-col gap-1">
            <div className="flex items-center gap-2">
              {editing ? (
                <>
                  <input
                    value={renameValue}
                    onChange={(e) => setRenameValue(e.target.value)}
                    autoFocus
                    disabled={busy}
                    className={`flex-1 ${inputFieldSurface} px-3 py-1.5 text-sm text-white`}
                  />
                  <button
                    type="button"
                    aria-label="Save rename"
                    disabled={busy}
                    onClick={() => void handleRename(label)}
                    className="p-1.5 rounded-md text-neutral-300 hover:bg-white/10 disabled:opacity-50"
                  >
                    <Check className="w-4 h-4" />
                  </button>
                  <button
                    type="button"
                    aria-label="Cancel rename"
                    disabled={busy}
                    onClick={() => setRenaming(null)}
                    className="p-1.5 rounded-md text-neutral-300 hover:bg-white/10 disabled:opacity-50"
                  >
                    <X className="w-4 h-4" />
                  </button>
                </>
              ) : (
                <>
                  <span className="flex-1 text-sm text-neutral-200">
                    {label}
                  </span>
                  <button
                    type="button"
                    aria-label={`Rename ${label}`}
                    disabled={busy}
                    onClick={() => {
                      setRenaming(label)
                      setRenameValue(label)
                      setMessage(null)
                    }}
                    className="p-1.5 rounded-md text-neutral-400 hover:bg-white/10 hover:text-white disabled:opacity-50"
                  >
                    <Pencil className="w-3.5 h-3.5" />
                  </button>
                  <button
                    type="button"
                    aria-label={`Delete ${label}`}
                    disabled={busy || total > 0}
                    title={
                      total > 0
                        ? `Used by ${total} record${total === 1 ? '' : 's'} (${usageDetail(label)})`
                        : `Delete ${label}`
                    }
                    onClick={() =>
                      void run(
                        () => deleteOption(dropdownKey, label),
                        `Deleted "${label}"`,
                      )
                    }
                    className="p-1.5 rounded-md text-neutral-400 hover:bg-white/10 hover:text-red-400 disabled:opacity-30 disabled:cursor-not-allowed"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </>
              )}
            </div>
            {total > 0 && !editing && (
              <p className="text-caption text-neutral-600 pl-1">
                used by {total} record{total === 1 ? '' : 's'} — rename to
                update them, delete is blocked
              </p>
            )}
          </div>
        )
      })}

      <div className="flex items-center gap-2 mt-1">
        <input
          value={newLabel}
          onChange={(e) => setNewLabel(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') {
              e.preventDefault()
              void handleAdd()
            }
          }}
          placeholder={`New ${displayName.toLowerCase()} option`}
          disabled={busy}
          className={`flex-1 ${inputFieldSurface} px-3 py-1.5 text-sm text-white placeholder-neutral-600`}
        />
        <button
          type="button"
          onClick={() => void handleAdd()}
          disabled={busy || !newLabel.trim()}
          className={`px-3 py-1.5 rounded-lg text-sm flex items-center gap-1 ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
        >
          <Plus className="w-3.5 h-3.5" />
          Add
        </button>
      </div>

      {message && (
        <p
          className={`text-caption ${message.ok ? 'text-emerald-400' : 'text-red-400'}`}
        >
          {message.text}
        </p>
      )}
    </div>
  )
}
