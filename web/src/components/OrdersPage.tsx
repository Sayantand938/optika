import { useEffect, useMemo, useState } from 'react'
import { SearchBar } from './SearchBar'
import { AddButton } from './AddButton'
import { OrderTable } from './OrderTable'
import { useCustomerStore } from '../stores/useCustomerStore'
import { useOrderListStore } from '../stores/useOrderListStore'

interface OrdersPageProps {
  onNewOrder: () => void
}

// Orders tab: the order list, laid out like the Customers/Products pages
// (title + count block, search + add row, table below). "New order" opens
// the wizard (App switches views); drafts can be deleted from their row's
// kebab menu. Rows stay static — orders have no preview page.
export function OrdersPage({ onNewOrder }: OrdersPageProps) {
  const orders = useOrderListStore((s) => s.orders)
  const loading = useOrderListStore((s) => s.loading)
  const error = useOrderListStore((s) => s.error)
  const loadOrders = useOrderListStore((s) => s.loadOrders)
  const deleteOrder = useOrderListStore((s) => s.deleteOrder)
  const customers = useCustomerStore((s) => s.customers)
  const loadCustomers = useCustomerStore((s) => s.loadCustomers)
  const [search, setSearch] = useState('')

  useEffect(() => {
    void loadOrders()
    void loadCustomers()
  }, [loadOrders, loadCustomers])

  const customerName = (id: string) => {
    const c = customers.find((c) => c.id === id)
    return c ? `${c.firstName} ${c.lastName}` : '—'
  }

  // Search covers order number, customer name, status, and order date.
  const filtered = useMemo(() => {
    if (!search.trim()) return orders
    const q = search.toLowerCase()
    return orders.filter((o) => {
      const c = customers.find((c) => c.id === o.customerId)
      const name = c ? `${c.firstName} ${c.lastName}` : ''
      return (
        o.orderNumber.toLowerCase().includes(q) ||
        name.toLowerCase().includes(q) ||
        o.status.toLowerCase().includes(q) ||
        o.orderDate.toLowerCase().includes(q)
      )
    })
  }, [orders, customers, search])

  async function handleDelete(id: string) {
    try {
      await deleteOrder(id)
    } catch {
      // Surfaced via the store's error state above the table.
    }
  }

  return (
    <div className="flex-1 min-w-0 h-full overflow-hidden flex flex-col bg-navy-950 p-4 md:p-8">
      <div className="mb-6">
        <h2 className="text-2xl font-bold text-white mb-1">Orders</h2>
        <p className="text-neutral-500 text-sm">
          {filtered.length} of {orders.length} orders
        </p>
      </div>

      <div className="mb-4 flex items-stretch gap-3">
        <div className="flex-1">
          <SearchBar
            value={search}
            onChange={setSearch}
            placeholder="Search by order no, customer, status..."
          />
        </div>
        <AddButton onClick={onNewOrder} label="New order" />
      </div>

      {error && <p className="mb-4 text-sm text-red-400">{error}</p>}
      {loading && orders.length === 0 ? (
        <p className="text-neutral-400">Loading orders…</p>
      ) : (
        <OrderTable
          orders={filtered}
          customerName={customerName}
          onDelete={(id) => void handleDelete(id)}
        />
      )}
    </div>
  )
}
