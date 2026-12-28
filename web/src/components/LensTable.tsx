import { Pill } from './Pill'
import { cardShadow, mobileCardSurface, navyCardGradient, tableHeaderBand, tableRowHover, tableRowStripe } from '../theme/surfaces'
import type { Lens } from '../types'

interface LensTableProps {
  lenses: Lens[]
  onRowClick: (id: string) => void
}

export function LensTable({ lenses, onRowClick }: LensTableProps) {
  if (lenses.length === 0) {
    return (
      <div className="text-center py-12 text-neutral-500">
        No lenses found
      </div>
    )
  }

  return (
    <>
      {/* Mobile: card list (below md) */}
      <div className="md:hidden flex-1 min-h-0 overflow-y-auto flex flex-col gap-3">
        {lenses.map((lens) => (
          <button
            key={lens.id}
            type="button"
            onClick={() => onRowClick(lens.id)}
            className={`${mobileCardSurface} w-full text-left cursor-pointer active:opacity-70`}
          >
            <div className="flex items-start justify-between gap-3">
              <div className="min-w-0">
                <p className="text-white font-medium truncate">
                  {lens.brandName} {lens.modelCode}
                </p>
                <div className="mt-1.5 flex items-center gap-2 flex-wrap">
                  <Pill
                    label={lens.lensType}
                    variant={lens.lensType === 'Progressive' ? 'strong' : 'subtle'}
                  />
                  <span className="text-sm text-neutral-400">
                    {lens.lensMaterial}, {lens.lensCoating}, {lens.lensIndex.toFixed(2)}
                  </span>
                </div>
              </div>
              <div className="text-right shrink-0">
                <p className="text-white font-medium tabular-nums whitespace-nowrap">
                  ₹{lens.offerPrice.toLocaleString('en-IN')}
                </p>
                <p className="text-sm text-neutral-500 line-through tabular-nums whitespace-nowrap">
                  ₹{lens.mrp.toLocaleString('en-IN')}
                </p>
              </div>
            </div>
          </button>
        ))}
      </div>

      {/* Desktop: table (md and up) */}
      <div className={`hidden md:block flex-1 min-h-0 overflow-auto rounded-xl ${navyCardGradient} ${cardShadow}`}>
        <table className="w-full text-base">
          <thead>
            <tr className={tableHeaderBand}>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Brand</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Model Code</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Type</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Material</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Coating</th>
              <th className="px-4 py-3 text-right text-neutral-400 font-medium whitespace-nowrap">Index</th>
              <th className="px-4 py-3 text-right text-neutral-400 font-medium whitespace-nowrap">MRP</th>
              <th className="px-4 py-3 text-right text-neutral-400 font-medium whitespace-nowrap">Offer Price</th>
            </tr>
          </thead>
          <tbody>
            {lenses.map((lens) => (
              <tr
                key={lens.id}
                onClick={() => onRowClick(lens.id)}
                className={`${tableRowStripe} ${tableRowHover} transition-colors cursor-pointer`}
              >
                <td className="px-4 py-3 text-white font-medium whitespace-nowrap">{lens.brandName}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{lens.modelCode}</td>
                <td className="px-4 py-3 whitespace-nowrap">
                  <Pill
                    label={lens.lensType}
                    variant={lens.lensType === 'Progressive' ? 'strong' : 'subtle'}
                  />
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{lens.lensMaterial}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{lens.lensCoating}</td>
                <td className="px-4 py-3 text-right text-neutral-300 font-medium whitespace-nowrap tabular-nums">
                  {lens.lensIndex.toFixed(2)}
                </td>
                <td className="px-4 py-3 text-right text-neutral-500 line-through whitespace-nowrap tabular-nums">
                  ₹{lens.mrp.toLocaleString('en-IN')}
                </td>
                <td className="px-4 py-3 text-right text-white font-medium whitespace-nowrap tabular-nums">
                  ₹{lens.offerPrice.toLocaleString('en-IN')}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}
