import { ArrowLeft } from 'lucide-react'
import { WizardStepper } from './WizardStepper'
import { OrderStepCustomer } from './OrderStepCustomer'
import { OrderStepConsultation } from './OrderStepConsultation'
import { OrderStepProducts } from './OrderStepProducts'
import { OrderStepBilling } from './OrderStepBilling'
import { OrderStepSummary } from './OrderStepSummary'
import { useOrderStore } from '../stores/useOrderStore'
import { useOrderConsultationStore } from '../stores/useOrderConsultationStore'
import { useOrderItemsStore } from '../stores/useOrderItemsStore'
import { useOrderBillingStore } from '../stores/useOrderBillingStore'
import { secondaryButtonSurface } from '../theme/surfaces'

const WIZARD_STEPS = [
  { id: 'customer', label: 'Customer & Date' },
  { id: 'consultation', label: 'Consultation' },
  { id: 'products', label: 'Products' },
  { id: 'billing', label: 'Billing' },
  { id: 'summary', label: 'Summary' },
] as const

interface OrderWizardPageProps {
  onCreateCustomer: (query: string) => void
  /** Return to the order list (rendered as a back button when provided). */
  onExit?: () => void
}

// Orders page: the order wizard. Steps are data — later steps slot into
// WIZARD_STEPS without restructuring (docs/features/order_wizard.md).
// Each step persists to the same draft; step 5 confirms it.
export function OrderWizardPage({ onCreateCustomer, onExit }: OrderWizardPageProps) {
  const currentStep = useOrderStore((s) => s.currentStep)

  function handleStartAnother() {
    useOrderStore.getState().reset()
    useOrderConsultationStore.getState().reset()
    useOrderItemsStore.getState().reset()
    useOrderBillingStore.getState().reset()
  }

  return (
    <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
      <div className="max-w-5xl">
        {onExit && (
          <button
            type="button"
            onClick={onExit}
            className={`mb-4 inline-flex items-center gap-2 px-4 py-2 rounded-lg ${secondaryButtonSurface}`}
          >
            <ArrowLeft className="w-4 h-4" />
            Back to orders
          </button>
        )}
        <h2 className="text-2xl font-bold text-white mb-1">New Order</h2>
        <p className="text-neutral-500 text-sm mb-6">
          Step {currentStep} of {WIZARD_STEPS.length}
        </p>

        <WizardStepper steps={WIZARD_STEPS} currentStep={currentStep} />

        {currentStep === 1 && (
          <OrderStepCustomer onCreateCustomer={onCreateCustomer} />
        )}
        {currentStep === 2 && <OrderStepConsultation />}
        {currentStep === 3 && <OrderStepProducts />}
        {currentStep === 4 && <OrderStepBilling />}
        {currentStep === 5 && (
          <OrderStepSummary onStartAnother={handleStartAnother} />
        )}
      </div>
    </div>
  )
}
