import { navyAccentGradient } from '../theme/surfaces'
import { MENU_ITEMS, type PageId } from '../types'

interface SidebarProps {
  activePage: PageId
  onNavigate: (page: PageId) => void
}

/** Side rail — big screens only (md and up). Small screens use the
 *  BottomNav instead. */
export function Sidebar({ activePage, onNavigate }: SidebarProps) {
  return (
    <aside className="hidden md:flex w-64 shrink-0 h-full bg-navy-950 flex-col shadow-[8px_0_24px_rgba(0,0,0,0.45)]">
      {/* Logo / Brand */}
      <div className="p-6 flex items-center gap-3">
        <img src="/logo.png" alt="" className="w-9 h-9 shrink-0" />
        <h1 className="text-2xl font-bold text-white tracking-tight">Optika</h1>
      </div>

      {/* Navigation */}
      <nav className="flex-1 p-4 overflow-y-auto">
        <ul className="space-y-1">
          {MENU_ITEMS.map((item) => {
            const Icon = item.icon
            return (
              <li key={item.id}>
                <button
                  onClick={() => onNavigate(item.id)}
                  className={`relative w-full flex items-center gap-3 px-4 py-3 rounded-lg text-left transition-colors ${
                    activePage === item.id
                      ? `${navyAccentGradient} text-white shadow-md shadow-black/40`
                      : 'text-neutral-400 hover:bg-navy-800 hover:text-neutral-200'
                  }`}
                >
                  {activePage === item.id && (
                    // White accent bar marking the active page, flush with
                    // the left end of the pill.
                    <span
                      aria-hidden="true"
                      className="absolute left-0 top-1/2 h-6 w-1 -translate-y-1/2 rounded-r-full bg-white"
                    />
                  )}
                  <Icon className="w-5 h-5" />
                  <span className="font-medium">{item.label}</span>
                </button>
              </li>
            )
          })}
        </ul>
      </nav>

      {/* Footer */}
      <div className="p-4">
        <p className="text-xs text-neutral-600">v1.0.0</p>
      </div>
    </aside>
  )
}
