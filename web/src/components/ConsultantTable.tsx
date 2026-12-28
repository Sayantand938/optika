import { Avatar } from './Avatar'
import { RoleBadge } from './RoleBadge'
import { cardShadow, mobileCardSurface, navyCardGradient, tableHeaderBand, tableRowHover, tableRowStripe } from '../theme/surfaces'
import type { Consultant } from '../types'

interface ConsultantTableProps {
  consultants: Consultant[]
  onRowClick: (id: string) => void
}

export function ConsultantTable({ consultants, onRowClick }: ConsultantTableProps) {
  if (consultants.length === 0) {
    return (
      <div className="text-center py-12 text-neutral-500">
        No consultants found
      </div>
    )
  }

  return (
    <>
      {/* Mobile: card list (below md) */}
      <div className="md:hidden flex-1 min-h-0 overflow-y-auto flex flex-col gap-3">
        {consultants.map((consultant) => (
          <button
            key={consultant.id}
            type="button"
            onClick={() => onRowClick(consultant.id)}
            className={`${mobileCardSurface} w-full text-left cursor-pointer active:opacity-70`}
          >
            <div className="flex items-center gap-3">
              <Avatar
                firstName={consultant.firstName}
                lastName={consultant.lastName}
              />
              <div className="flex-1 min-w-0">
                <p className="text-white font-medium truncate">
                  {consultant.salutation} {consultant.firstName} {consultant.lastName}
                </p>
                <div className="mt-1">
                  <RoleBadge role={consultant.role} />
                </div>
              </div>
              <p className="text-white font-medium tabular-nums whitespace-nowrap">
                ₹{consultant.fees.toLocaleString('en-IN')}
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
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Role</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Phone 1</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Phone 2</th>
              <th className="px-4 py-3 text-right text-neutral-400 font-medium whitespace-nowrap">Fees</th>
            </tr>
          </thead>
          <tbody>
            {consultants.map((consultant) => (
              <tr
                key={consultant.id}
                onClick={() => onRowClick(consultant.id)}
                className={`${tableRowStripe} ${tableRowHover} transition-colors cursor-pointer`}
              >
                <td className="px-4 py-3 text-white font-medium whitespace-nowrap">
                  <div className="flex items-center gap-3">
                    <Avatar
                      firstName={consultant.firstName}
                      lastName={consultant.lastName}
                    />
                    <span>
                      {consultant.salutation} {consultant.firstName} {consultant.lastName}
                    </span>
                  </div>
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{consultant.gender}</td>
                <td className="px-4 py-3 whitespace-nowrap">
                  <RoleBadge role={consultant.role} />
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap tabular-nums">{consultant.phone1}</td>
                <td className="px-4 py-3 text-neutral-500 whitespace-nowrap tabular-nums">{consultant.phone2 ?? '—'}</td>
                <td className="px-4 py-3 text-right text-neutral-300 font-medium whitespace-nowrap tabular-nums">
                  ₹{consultant.fees.toLocaleString('en-IN')}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}
