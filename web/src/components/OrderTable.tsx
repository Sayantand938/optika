import { KebabMenu } from './KebabMenu'
import { cardShadow, chipSubtleSurface, mobileCardSurface, navyCardGradient, tableHeaderBand, tableRowHover, tableRowStripe } from '../theme/surfaces'
import type { Order } from '../types'

interface OrderTableProps {
  orders: Order[]
  customerName: (id: string) => string
  onDelete: (id: string) => void
}

const statusClass: Record<Order['status'], string> = {
  draft: chipSubtleSurface,
  confirmed: 'bg-green-900/40 text-green-400',
  cancelled: 'bg-red-900/40 text-red-400',
}

// Pure props table (like CustomerTable). Only draft rows expose a delete
// action — confirmed/cancelled orders are permanent records (the server
// enforces the same rule).
export function OrderTable({ orders, customerName, onDelete }: OrderTableProps) {
  if (orders.length === 0) {
    return (
      <div className="text-center py-12 text-neutral-500">
        No orders yet — create one with “New order”
      </div>
    )
  }

  return (
    <>
      {/* Mobile: card list (below md) — orders are not row-clickable */}
      <div className="md:hidden flex-1 min-h-0 overflow-y-auto flex flex-col gap-3">
        {orders.map((o) => (
          <div key={o.id} className={`${mobileCardSurface} relative`}>
            <div className="flex items-center justify-between gap-3">
              <span className="text-white font-medium font-mono">{o.orderNumber}</span>
              <span
                className={`px-2.5 py-0.5 rounded-full text-xs ${statusClass[o.status]}`}
              >
                {o.status}
              </span>
            </div>
            <p className="text-neutral-300 mt-1.5">{customerName(o.customerId)}</p>
            <div className="flex items-center justify-between mt-2">
              <span className="text-sm text-neutral-500">{o.orderDate}</span>
              {o.status === 'draft' && (
                <KebabMenu onDelete={() => onDelete(o.id)} />
              )}
            </div>
          </div>
        ))}
      </div>

      {/* Desktop: table (md and up) */}
      <div className={`hidden md:block flex-1 min-h-0 overflow-auto rounded-xl ${navyCardGradient} ${cardShadow}`}>
        <table className="w-full text-base">
          <thead>
            <tr className={tableHeaderBand}>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Order ID</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Customer</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Order Date</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Status</th>
              <th className="px-4 py-3" />
            </tr>
          </thead>
          <tbody>
            {orders.map((o) => (
              <tr
                key={o.id}
                className={`${tableRowStripe} ${tableRowHover} transition-colors`}
              >
                <td className="px-4 py-3 text-white font-medium font-mono whitespace-nowrap">
                  {o.orderNumber}
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">
                  {customerName(o.customerId)}
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">
                  {o.orderDate}
                </td>
                <td className="px-4 py-3 whitespace-nowrap">
                  <span
                    className={`px-2.5 py-0.5 rounded-full text-xs ${statusClass[o.status]}`}
                  >
                    {o.status}
                  </span>
                </td>
                <td className="px-4 py-3 text-right whitespace-nowrap">
                  {o.status === 'draft' ? (
                    <KebabMenu onDelete={() => onDelete(o.id)} />
                  ) : (
                    <span className="text-neutral-600 text-xs pr-2">—</span>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}
