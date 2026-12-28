import { Check } from 'lucide-react'
import { THEME_OPTIONS, useThemeStore, type ThemeOption } from '../stores/useThemeStore'
import { cardShadow } from '../theme/surfaces'
import { DropdownManager } from './DropdownManager'

/** Miniature preview of a theme, rendered with the real utility
 *  classes. The swatch carries its own data-theme attribute, so the
 *  [data-theme='...'] blocks in index.css re-color it independently
 *  of the currently active root theme — no hardcoded hex anywhere
 *  (AGENTS.md Rule 15). */
function ThemeSwatch({ option }: { option: ThemeOption }) {
  return (
    <div
      data-theme={option.id}
      className="h-28 rounded-lg overflow-hidden bg-navy-950 p-3 flex flex-col gap-2"
    >
      <div className="flex items-center gap-2">
        <div className="w-6 h-6 rounded-full bg-avatar-teal flex items-center justify-center">
          <span className="text-[8px] leading-none font-medium text-on-avatar">OP</span>
        </div>
        <div className="flex-1 space-y-1">
          <div className="h-1.5 w-2/3 rounded-full bg-neutral-300" />
          <div className="h-1.5 w-1/3 rounded-full bg-neutral-600" />
        </div>
      </div>
      <div className="flex-1 rounded-md bg-navy-800 p-2 space-y-1">
        <div className="h-1.5 w-1/2 rounded-full bg-neutral-400" />
        <div className="h-1.5 w-3/4 rounded-full bg-neutral-700" />
      </div>
      <div className="h-5 w-16 rounded bg-linear-to-br from-accent-from to-accent-to flex items-center justify-center">
        <div className="h-1 w-8 rounded-full bg-on-accent" />
      </div>
    </div>
  )
}

function ThemeCard({
  option,
  active,
  onSelect,
}: {
  option: ThemeOption
  active: boolean
  onSelect: () => void
}) {
  return (
    <button
      type="button"
      onClick={onSelect}
      aria-pressed={active}
      className={`relative w-full text-left rounded-xl p-3 transition ${
        active ? 'ring-2 ring-white' : 'ring-1 ring-neutral-800 hover:ring-neutral-600'
      } bg-navy-900 ${cardShadow}`}
    >
      <ThemeSwatch option={option} />
      <div className="flex items-center gap-2 mt-3">
        <span className="text-white font-medium">{option.name}</span>
        {active && (
          <span className="ml-auto w-5 h-5 rounded-full bg-accent-from flex items-center justify-center">
            <Check className="w-3 h-3 text-on-accent" />
          </span>
        )}
      </div>
      <p className="text-neutral-500 text-caption mt-1">{option.description}</p>
    </button>
  )
}

export function SettingsPage() {
  const theme = useThemeStore((s) => s.theme)
  const setTheme = useThemeStore((s) => s.setTheme)

  return (
    <div className="flex-1 overflow-y-auto bg-navy-950 p-4 md:p-8">
      <div className="max-w-5xl mx-auto">
        <h2 className="text-2xl font-bold text-white mb-1">Settings</h2>
        <p className="text-neutral-500 mb-8">Make Optika yours.</p>

        <h3 className="text-neutral-400 text-caption font-medium tracking-widest uppercase mb-3">
          Appearance
        </h3>
        <div className="grid grid-cols-1 sm:grid-cols-2 xl:grid-cols-4 gap-4">
          {THEME_OPTIONS.map((option) => (
            <ThemeCard
              key={option.id}
              option={option}
              active={theme === option.id}
              onSelect={() => setTheme(option.id)}
            />
          ))}
        </div>
        <p className="text-neutral-600 text-caption mt-4">
          The theme applies instantly and is remembered on this device.
        </p>

        <h3 className="text-neutral-400 text-caption font-medium tracking-widest uppercase mt-10 mb-1">
          Dropdowns
        </h3>
        <p className="text-neutral-500 text-sm mb-3">
          Manage the option lists used across the app's forms. Renaming
          an option updates every record that uses it; deleting is
          blocked while records still reference it.
        </p>
        <DropdownManager />
      </div>
    </div>
  )
}
