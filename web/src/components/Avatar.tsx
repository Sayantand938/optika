// Initials avatar for people (customers, consultants). No image data is
// stored: the initials come from the name and the background color is
// derived deterministically from the full name, so a person keeps the
// same color in every table and preview. Colors are design tokens from
// the @theme block of web/src/index.css (AGENTS.md Rule 15) — muted
// lens-coating tints that sit quietly in the OLED dark theme.

const AVATAR_COLOR_CLASSES = [
  'bg-avatar-teal',
  'bg-avatar-violet',
  'bg-avatar-amber',
  'bg-avatar-green',
  'bg-avatar-rose',
  'bg-avatar-blue',
] as const

/** Deterministic non-negative hash of a string (32-bit). */
function hashName(name: string): number {
  let hash = 0
  for (let i = 0; i < name.length; i++) {
    hash = (hash * 31 + name.charCodeAt(i)) >>> 0
  }
  return hash
}

interface AvatarProps {
  firstName: string
  lastName: string
  /** sm = table rows (32px), lg = preview headers (64px). */
  size?: 'sm' | 'lg'
}

export function Avatar({ firstName, lastName, size = 'sm' }: AvatarProps) {
  const initials = `${firstName.charAt(0)}${lastName.charAt(0)}`.toUpperCase()
  const colorClass =
    AVATAR_COLOR_CLASSES[
      hashName(`${firstName} ${lastName}`) % AVATAR_COLOR_CLASSES.length
    ]
  const sizeClass =
    size === 'lg'
      ? 'h-16 w-16 rounded-2xl text-h2'
      : 'h-8 w-8 rounded-lg text-label'

  return (
    <div
      aria-hidden="true"
      className={`${sizeClass} ${colorClass} flex shrink-0 items-center justify-center font-medium text-on-avatar shadow-md shadow-black/40`}
    >
      {initials}
    </div>
  )
}
