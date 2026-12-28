import type { ReactNode } from 'react'
import { cardGradient, cardShadow } from '../theme/surfaces'

interface WizardCardProps {
  title: string
  description?: string
  children: ReactNode
}

/** Card wrapper shared by every wizard step — until v5 only the summary
 *  was carded while the step forms floated bare on the page background. */
export function WizardCard({ title, description, children }: WizardCardProps) {
  return (
    <section
      className={`rounded-xl ${cardGradient} ${cardShadow} p-5 md:p-6`}
    >
      <h3 className="text-lg font-semibold text-white">{title}</h3>
      {description && (
        <p className="mt-1 text-sm text-neutral-500">{description}</p>
      )}
      <div className="mt-5">{children}</div>
    </section>
  )
}
