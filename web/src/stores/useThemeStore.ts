import { create } from 'zustand'

/** Theme ids — must match the [data-theme='...'] blocks in index.css
 *  (plus 'navy', the @theme base default with no override block). */
export type ThemeId = 'navy' | 'monochrome' | 'material' | 'cosmic'

export interface ThemeOption {
  id: ThemeId
  name: string
  description: string
}

export const THEME_OPTIONS: ThemeOption[] = [
  {
    id: 'navy',
    name: 'Navy',
    description: 'Deep navy surfaces on OLED black — the original Optika look.',
  },
  {
    id: 'monochrome',
    name: 'Monochrome',
    description: 'Pure black, white, and gray. Zero hue, maximum focus.',
  },
  {
    id: 'material',
    name: 'Material Stock',
    description: 'Default Material 3 light — purple primary on clean surfaces.',
  },
  {
    id: 'cosmic',
    name: 'Cosmic',
    description: 'Deep-space indigo with a violet-to-magenta accent.',
  },
]

const STORAGE_KEY = 'optika-theme'

function isThemeId(value: string | null): value is ThemeId {
  return value === 'navy' || value === 'monochrome' || value === 'material' || value === 'cosmic'
}

/** Apply a theme to the document root. 'navy' removes the attribute so
 *  the @theme base values apply. */
export function applyTheme(id: ThemeId) {
  if (id === 'navy') {
    delete document.documentElement.dataset.theme
  } else {
    document.documentElement.dataset.theme = id
  }
}

function storedTheme(): ThemeId {
  try {
    const raw = localStorage.getItem(STORAGE_KEY)
    if (isThemeId(raw)) return raw
  } catch {
    // localStorage unavailable (private mode) — fall through to default.
  }
  return 'navy'
}

/** Read the persisted theme and apply it. Called from main.tsx before
 *  the first render so there is no flash of the wrong theme. */
export function applyStoredTheme() {
  applyTheme(storedTheme())
}

interface ThemeStore {
  theme: ThemeId
  setTheme: (id: ThemeId) => void
}

// AGENTS.md Rule 8: Zustand for shared state. Persistence is a plain
// localStorage string (not the persist middleware) so main.tsx can
// apply the theme synchronously before React mounts.
export const useThemeStore = create<ThemeStore>((set) => ({
  theme: storedTheme(),
  setTheme: (id) => {
    applyTheme(id)
    try {
      localStorage.setItem(STORAGE_KEY, id)
    } catch {
      // Persistence is best-effort; the theme still applies in-session.
    }
    set({ theme: id })
  },
}))
