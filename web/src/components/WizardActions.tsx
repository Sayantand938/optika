import type { ReactNode } from 'react'

interface WizardActionsProps {
  error: string | null
  hint?: string
  /** The action button(s) — submit buttons for form steps, plain
   *  buttons for steps that persist continuously (items) or terminally
   *  (confirm). */
  children: ReactNode
}

/** Shared action row for every wizard step: a styled error banner above
 *  a consistent button + hint row (replaces the bare red text each step
 *  used to render). */
export function WizardActions({ error, hint, children }: WizardActionsProps) {
  return (
    <div className="mt-6">
      {error && (
        <p
          role="alert"
          className="mb-4 rounded-lg border border-red-500/30 bg-red-500/10 px-4 py-2.5 text-sm text-red-300"
        >
          {error}
        </p>
      )}
      <div className="flex flex-wrap items-center gap-3">
        {children}
        {hint && <span className="text-xs text-neutral-500">{hint}</span>}
      </div>
    </div>
  )
}
