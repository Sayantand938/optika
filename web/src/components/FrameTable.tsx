import { Pill } from './Pill'
import { cardShadow, mobileCardSurface, navyCardGradient, tableHeaderBand, tableRowHover, tableRowStripe } from '../theme/surfaces'
import type { Frame } from '../types'

interface FrameTableProps {
  frames: Frame[]
  onRowClick: (id: string) => void
}

export function FrameTable({ frames, onRowClick }: FrameTableProps) {
  if (frames.length === 0) {
    return (
      <div className="text-center py-12 text-neutral-500">
        No frames found
      </div>
    )
  }

  return (
    <>
      {/* Mobile: card list (below md) */}
      <div className="md:hidden flex-1 min-h-0 overflow-y-auto flex flex-col gap-3">
        {frames.map((frame) => (
          <button
            key={frame.id}
            type="button"
            onClick={() => onRowClick(frame.id)}
            className={`${mobileCardSurface} w-full text-left cursor-pointer active:opacity-70`}
          >
            <div className="flex items-start justify-between gap-3">
              <div className="min-w-0">
                <p className="text-white font-medium truncate">
                  {frame.brandName} {frame.modelCode}
                </p>
                <div className="mt-1.5 flex items-center gap-2 flex-wrap">
                  <Pill
                    label={frame.frameCategory}
                    variant={frame.frameCategory === 'Sunglass' ? 'strong' : 'subtle'}
                  />
                  <span className="text-sm text-neutral-400">
                    {frame.gender}, {frame.frameMaterial}, {frame.frameShape}
                  </span>
                </div>
              </div>
              <div className="text-right shrink-0">
                <p className="text-white font-medium tabular-nums whitespace-nowrap">
                  ₹{frame.offerPrice.toLocaleString('en-IN')}
                </p>
                <p className="text-sm text-neutral-500 line-through tabular-nums whitespace-nowrap">
                  ₹{frame.mrp.toLocaleString('en-IN')}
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
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Category</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Gender</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Material</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Shape</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Color</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Size</th>
              <th className="px-4 py-3 text-left text-neutral-400 font-medium whitespace-nowrap">Warranty</th>
              <th className="px-4 py-3 text-right text-neutral-400 font-medium whitespace-nowrap">MRP</th>
              <th className="px-4 py-3 text-right text-neutral-400 font-medium whitespace-nowrap">Offer Price</th>
            </tr>
          </thead>
          <tbody>
            {frames.map((frame) => (
              <tr
                key={frame.id}
                onClick={() => onRowClick(frame.id)}
                className={`${tableRowStripe} ${tableRowHover} transition-colors cursor-pointer`}
              >
                <td className="px-4 py-3 text-white font-medium whitespace-nowrap">{frame.brandName}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.modelCode}</td>
                <td className="px-4 py-3 whitespace-nowrap">
                  <Pill
                    label={frame.frameCategory}
                    variant={frame.frameCategory === 'Sunglass' ? 'strong' : 'subtle'}
                  />
                </td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.gender}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.frameMaterial}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.frameShape}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.frameColor}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.size}</td>
                <td className="px-4 py-3 text-neutral-300 whitespace-nowrap">{frame.warranty}</td>
                <td className="px-4 py-3 text-right text-neutral-500 line-through whitespace-nowrap tabular-nums">
                  ₹{frame.mrp.toLocaleString('en-IN')}
                </td>
                <td className="px-4 py-3 text-right text-white font-medium whitespace-nowrap tabular-nums">
                  ₹{frame.offerPrice.toLocaleString('en-IN')}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </>
  )
}
