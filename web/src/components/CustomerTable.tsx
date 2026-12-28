import { Avatar } from './Avatar'
import { cardShadow, mobileCardSurface, navyCardGradient, tableHeaderBand, tableRowHover, tableRowStripe } from '../theme/surfaces'
import type { Customer } from '../types'

interface CustomerTableProps {
  customers: Customer[]
  onRowClick: (id: string) => void
}

export function CustomerTable({ customers, onRowClick }: CustomerTableProps) {
  if (customers.length === 0) {
    return (
      <div className="text-center py-12 text-neutral-500">
        No customers found
      </div>
    )
  }

  return (
    <>
      {/* Mobile: card list (below md) */}
      <div className="md:hidden flex-1 min-h-0 overflow-y-auto flex flex-col gap-3">
        {customers.map((customer) => (
          <button
            key={customer.id}
            type="button"
            onClick={() => onRowClick(customer.id)}
            className={`${mobileCardSurface} w-full text-left cursor-pointer active:opacity-70`}
          >
            <div className="flex items-center gap-3">
              <Avatar
                firstName={customer.firstName}
                lastName={customer.lastName}
              />
              <div className="flex-1 min-w-0">
                <p className="text-white font-medium truncate">
                  {customer.salutation} {customer.firstName} {customer.lastName}
                </p>
                <p className="text-sm text-neutral-400">
                  {customer.gender}, {customer.ageGroup}
                </p>
              </div>
              <p className="text-sm text-neutral-300 tabular-nums whitespace-nowrap">
                {customer.phone1}
              </p>
            </div>
          </button>
        ))}
      </div>

      {/* Desktop: table (md and up) */}
      <div className={`hidden md:block flex-1 min-h-0 overflow-auto rounded-xl ${navyCardGradient} ${cardShadow}`}>
        <table className="w-full text-base">
          <thead>
            <tr className={tableHeaderBand}>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Name</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Gender</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Age Group</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Phone 1</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Phone 2</th>
            </tr>
          </thead>
          <tbody>
            {customers.map((customer) => (
              <tr
                key={customer.id}
                onClick={() => onRowClick(customer.id)}
                className={`${tableRowStripe} ${tableRowHover} transition-colors cursor-pointer`}
              >
                <td className="px-4 py-3 text-white font-medium whitespace-nowrap">
                  <div className="flex items-center gap-3">
                    <Avatar
                      firstName={customer.firstName}
                      lastName={customer.lastName}
                    />
                    <span>
                      {customer.salutation} {customer.firstName} {customer.lastName}
                    </span>
                  </div>
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{customer.gender}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{customer.ageGroup}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap tabular-nums">{customer.phone1}</td>
                <td className="px-4 py-3 text-neutral-500 whitespace-nowrap tabular-nums">{customer.phone2 ?? '—'}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}
