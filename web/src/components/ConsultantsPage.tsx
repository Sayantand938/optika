import { useEffect, useMemo, useState } from 'react'
import { SearchBar } from './SearchBar'
import { AddButton } from './AddButton'
import { ConsultantTable } from './ConsultantTable'
import { useConsultantStore } from '../stores/useConsultantStore'

interface ConsultantsPageProps {
  onAdd: () => void
  onPreview: (id: string) => void
}

export function ConsultantsPage({ onAdd, onPreview }: ConsultantsPageProps) {
  const consultants = useConsultantStore((s) => s.consultants)
  const loading = useConsultantStore((s) => s.loading)
  const error = useConsultantStore((s) => s.error)
  const loadConsultants = useConsultantStore((s) => s.loadConsultants)
  const [search, setSearch] = useState('')

  useEffect(() => {
    void loadConsultants()
  }, [loadConsultants])

  const filtered = useMemo(() => {
    if (!search.trim()) return consultants
    const q = search.toLowerCase()
    return consultants.filter(
      (c) =>
        c.firstName.toLowerCase().includes(q) ||
        c.lastName.toLowerCase().includes(q) ||
        c.role.toLowerCase().includes(q) ||
        c.phone1.includes(q) ||
        (c.email?.toLowerCase().includes(q) ?? false) ||
        (c.address?.toLowerCase().includes(q) ?? false),
    )
  }, [consultants, search])

  return (
    <div className="flex-1 min-w-0 h-full overflow-hidden flex flex-col bg-navy-950 p-4 md:p-8">
      <div className="mb-6">
        <h2 className="text-2xl font-bold text-white mb-1">Consultants</h2>
        <p className="text-neutral-500 text-sm">
          {filtered.length} of {consultants.length} consultants
        </p>
      </div>

      <div className="mb-4 flex items-stretch gap-3">
        <div className="flex-1">
          <SearchBar
            value={search}
            onChange={setSearch}
            placeholder="Search by name, role, phone..."
          />
        </div>
        <AddButton onClick={onAdd} label="Add consultant" />
      </div>

      {error && <p className="mb-4 text-sm text-red-400">{error}</p>}
      {loading && consultants.length === 0 ? (
        <p className="text-neutral-400">Loading consultants…</p>
      ) : (
        <ConsultantTable consultants={filtered} onRowClick={onPreview} />
      )}
    </div>
  )
}
