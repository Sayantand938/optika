import { useEffect, useMemo, useState } from 'react'
import { SearchBar } from './SearchBar'
import { AddButton } from './AddButton'
import { CustomerTable } from './CustomerTable'
import { useCustomerStore } from '../stores/useCustomerStore'

interface CustomersPageProps {
  onAdd: () => void
  onPreview: (id: string) => void
}

export function CustomersPage({ onAdd, onPreview }: CustomersPageProps) {
  const customers = useCustomerStore((s) => s.customers)
  const loading = useCustomerStore((s) => s.loading)
  const error = useCustomerStore((s) => s.error)
  const loadCustomers = useCustomerStore((s) => s.loadCustomers)
  const [search, setSearch] = useState('')

  useEffect(() => {
    void loadCustomers()
  }, [loadCustomers])

  const filtered = useMemo(() => {
    if (!search.trim()) return customers
    const q = search.toLowerCase()
    return customers.filter(
      (c) =>
        c.firstName.toLowerCase().includes(q) ||
        c.lastName.toLowerCase().includes(q) ||
        c.phone1.includes(q) ||
        (c.email?.toLowerCase().includes(q) ?? false) ||
        (c.address?.toLowerCase().includes(q) ?? false),
    )
  }, [customers, search])

  return (
    <div className="flex-1 min-w-0 h-full overflow-hidden flex flex-col bg-navy-950 p-4 md:p-8">
      <div className="mb-6">
        <h2 className="text-2xl font-bold text-white mb-1">Customers</h2>
        <p className="text-neutral-500 text-sm">
          {filtered.length} of {customers.length} customers
        </p>
      </div>

      <div className="mb-4 flex items-stretch gap-3">
        <div className="flex-1">
          <SearchBar
            value={search}
            onChange={setSearch}
            placeholder="Search by name, phone, email..."
          />
        </div>
        <AddButton onClick={onAdd} label="Add customer" />
      </div>

      {error && <p className="mb-4 text-sm text-red-400">{error}</p>}
      {loading && customers.length === 0 ? (
        <p className="text-neutral-400">Loading customers…</p>
      ) : (
        <CustomerTable customers={filtered} onRowClick={onPreview} />
      )}
    </div>
  )
}
