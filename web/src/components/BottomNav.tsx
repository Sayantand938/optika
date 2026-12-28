import { useEffect, useState } from 'react'
import { MoreHorizontal } from 'lucide-react'
import { cardShadow, navyAccentGradient } from '../theme/surfaces'
import { MENU_ITEMS, type PageId } from '../types'

interface BottomNavProps {
  activePage: PageId
  onNavigate: (page: PageId) => void
}

/** Primary destinations sit directly on the bar; the rest live in the
 *  More sheet. */
const PRIMARY_IDS: PageId[] = ['dashboard', 'orders', 'customers']

/** Bottom navigation — replaces the burger menu below md. Big screens
 *  keep the side rail (Sidebar). Primary items (Dashboard, Orders,
 *  Customers) sit on the bar; the remaining items open in the More
 *  sheet above it. */
export function BottomNav({ activePage, onNavigate }: BottomNavProps) {
  const [moreOpen, setMoreOpen] = useState(false)

  const primaryItems = MENU_ITEMS.filter((item) => PRIMARY_IDS.includes(item.id))
  const moreItems = MENU_ITEMS.filter((item) => !PRIMARY_IDS.includes(item.id))
  const moreActive = moreItems.some((item) => item.id === activePage)

  // Escape closes the More sheet.
  useEffect(() => {
    if (!moreOpen) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setMoreOpen(false)
    }
    document.addEventListener('keydown', onKey)
    return () => document.removeEventListener('keydown', onKey)
  }, [moreOpen])

  function navigate(page: PageId) {
    setMoreOpen(false)
    onNavigate(page)
  }

  return (
    <>
      {/* More sheet backdrop — touch-none blocks scroll of the page
          behind while the sheet is open. */}
      {moreOpen && (
        <div
          className="md:hidden fixed inset-0 z-40 bg-black/60 touch-none"
          onClick={() => setMoreOpen(false)}
        />
      )}

      {/* More sheet — the remaining destinations, above the bar. */}
      {moreOpen && (
        <div
          className={`md:hidden fixed bottom-20 inset-x-4 z-50 rounded-xl border border-navy-800 bg-navy-900 p-2 ${cardShadow}`}
        >
          {moreItems.map((item) => {
            const Icon = item.icon
            const active = activePage === item.id
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => navigate(item.id)}
                className={`relative w-full flex items-center gap-3 px-4 py-3 rounded-lg text-left transition-colors ${
                  active
                    ? `${navyAccentGradient} text-white`
                    : 'text-neutral-300 hover:bg-navy-800'
                }`}
              >
                {active && (
                  <span
                    aria-hidden="true"
                    className="absolute left-0 top-1/2 h-6 w-1 -translate-y-1/2 rounded-r-full bg-white"
                  />
                )}
                <Icon className="w-5 h-5" />
                <span className="font-medium">{item.label}</span>
              </button>
            )
          })}
        </div>
      )}

      {/* The bar itself — a static flex child of the app column, so the
          page content scrolls above it instead of hiding behind it. */}
      <nav className="md:hidden shrink-0 bg-navy-950 border-t border-navy-800 pb-[env(safe-area-inset-bottom)]">
        <div className="flex items-stretch">
          {primaryItems.map((item) => {
            const Icon = item.icon
            const active = activePage === item.id
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => navigate(item.id)}
                className={`relative flex-1 flex flex-col items-center gap-1 py-2.5 transition-colors active:bg-navy-800 ${
                  active ? 'text-white' : 'text-neutral-400'
                }`}
              >
                {active && (
                  // White accent bar on the top edge, echoing the sidebar.
                  <span
                    aria-hidden="true"
                    className="absolute top-0 h-0.5 w-10 rounded-b-full bg-white"
                  />
                )}
                <Icon className="w-5 h-5" />
                <span className="text-[11px] font-medium">{item.label}</span>
              </button>
            )
          })}
          <button
            type="button"
            onClick={() => setMoreOpen((open) => !open)}
            aria-label="More destinations"
            aria-expanded={moreOpen}
            className={`relative flex-1 flex flex-col items-center gap-1 py-2.5 transition-colors active:bg-navy-800 ${
              moreActive || moreOpen ? 'text-white' : 'text-neutral-400'
            }`}
          >
            {(moreActive || moreOpen) && (
              <span
                aria-hidden="true"
                className="absolute top-0 h-0.5 w-10 rounded-b-full bg-white"
              />
            )}
            <MoreHorizontal className="w-5 h-5" />
            <span className="text-[11px] font-medium">More</span>
          </button>
        </div>
      </nav>
    </>
  )
}
