import { Check } from 'lucide-react'
import { accentGradient } from '../theme/surfaces'

interface WizardStep {
  id: string
  label: string
  /** false = not built yet; inactive steps get a "(soon)" tag. */
  implemented?: boolean
}

interface WizardStepperProps {
  steps: readonly WizardStep[]
  currentStep: number // 1-based
}

// Extensible wizard shell: steps are data, so later steps are added by
// extending the list — no restructuring (docs/features/order_wizard.md).
// Completed steps show a check, the active step uses the accent gradient.
export function WizardStepper({ steps, currentStep }: WizardStepperProps) {
  return (
    <ol className="flex items-center gap-2 sm:gap-3 mb-6 md:mb-8">
      {steps.map((step, i) => {
        const n = i + 1
        const done = n < currentStep
        const active = n === currentStep
        return (
          <li key={step.id} className="flex items-center gap-2 sm:gap-3">
            <span
              className={`w-8 h-8 rounded-full flex items-center justify-center text-sm font-medium shadow-md shadow-black/40 ${
                active
                  ? `${accentGradient} text-on-accent`
                  : done
                    ? 'bg-navy-700 text-white'
                    : 'border border-navy-800 text-neutral-500'
              }`}
            >
              {done ? <Check className="w-4 h-4" /> : n}
            </span>
            <span
              className={`hidden sm:inline text-sm font-medium ${
                active ? 'text-white' : done ? 'text-neutral-300' : 'text-neutral-500'
              }`}
            >
              {step.label}
              {!active && !done && step.implemented === false && (
                <span className="text-xs text-neutral-600"> (soon)</span>
              )}
            </span>
            {n < steps.length && (
              <span
                className={`w-4 sm:w-8 h-px ${done ? 'bg-navy-700' : 'bg-navy-800'}`}
                aria-hidden="true"
              />
            )}
          </li>
        )
      })}
    </ol>
  )
}
