import { ArrowLeft, CheckCircle2 } from 'lucide-react'
import { WizardStepper } from './WizardStepper'
import { OrderStepCustomer } from './OrderStepCustomer'
import { OrderStepConsultation } from './OrderStepConsultation'
import { useOrderStore } from '../stores/useOrderStore'
import { chipSubtleSurface, navyCardGradient, secondaryButtonSurface } from '../theme/surfaces'

const WIZARD_STEPS = [
  { id: 'customer', label: 'Customer & Date' },
  { id: 'consultation', label: 'Consultation & Prescription' },
  { id: 'review', label: 'Review', implemented: false },
] as const

function formatPrescription(p: {
  odSph: number
  odCyl: number
  odAxis: number
  osSph: number
  osCyl: number
  osAxis: number
  pd: number
}): string {
  return `OD ${p.odSph} / ${p.odCyl} × ${p.odAxis}   OS ${p.osSph} / ${p.osCyl} × ${p.osAxis}   PD ${p.pd}`
}

interface OrderWizardPageProps {
  onCreateCustomer: (query: string) => void
  /** Return to the order list (rendered as a back button when provided). */
  onExit?: () => void
}

// Orders page: the order wizard. Steps are data — later steps (items,
// review) slot into WIZARD_STEPS without restructuring
// (docs/features/order_wizard.md).
export function OrderWizardPage({ onCreateCustomer, onExit }: OrderWizardPageProps) {
  const currentStep = useOrderStore((s) => s.currentStep)
  const savedOrder = useOrderStore((s) => s.savedOrder)
  const customers = useOrderStore((s) => s.customers)
  const consultants = useOrderStore((s) => s.consultants)
  const walkIn = useOrderStore((s) => s.walkIn)
  const reset = useOrderStore((s) => s.reset)

  const customer = savedOrder
    ? customers.find((c) => c.id === savedOrder.customerId)
    : undefined
  const consultant = savedOrder?.consultantId
    ? consultants.find((c) => c.id === savedOrder.consultantId)
    : undefined

  return (
    <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
      <div className="max-w-3xl">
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
          {currentStep < WIZARD_STEPS.length ? ' — more steps coming soon' : ''}
        </p>

        <WizardStepper steps={WIZARD_STEPS} currentStep={currentStep} />

        {savedOrder ? (
          <div className={`rounded-xl ${navyCardGradient} p-4 md:p-6 shadow-md shadow-black/40`}>
            <div className="flex items-center gap-3 mb-4">
              <CheckCircle2 className="w-6 h-6 text-green-400" />
              <h3 className="text-lg font-semibold text-white">
                Order details saved
              </h3>
            </div>
            <dl className="grid grid-cols-1 md:grid-cols-2 gap-3 text-sm">
              <div>
                <dt className="text-neutral-500">Customer</dt>
                <dd className="text-neutral-200">
                  {customer
                    ? `${customer.firstName} ${customer.lastName}`
                    : savedOrder.customerId}
                </dd>
              </div>
              <div>
                <dt className="text-neutral-500">Order date</dt>
                <dd className="text-neutral-200">{savedOrder.orderDate}</dd>
              </div>
              <div>
                <dt className="text-neutral-500">Consultation</dt>
                <dd className="text-neutral-200">
                  {walkIn || !savedOrder.consultantId
                    ? 'Walk-in (no consultant)'
                    : `${consultant ? `${consultant.salutation} ${consultant.firstName} ${consultant.lastName}` : savedOrder.consultantId} — ${savedOrder.consultationDate}`}
                </dd>
              </div>
              <div>
                <dt className="text-neutral-500">Status</dt>
                <dd>
                  <span className={`px-2.5 py-0.5 rounded-full ${chipSubtleSurface} text-xs`}>
                    {savedOrder.status}
                  </span>
                </dd>
              </div>
              {savedOrder.prescription && (
                <div className="col-span-1 md:col-span-2">
                  <dt className="text-neutral-500">Prescription</dt>
                  <dd className="text-neutral-200 font-mono text-xs">
                    {formatPrescription(savedOrder.prescription)}
                  </dd>
                </div>
              )}
              <div className="col-span-1 md:col-span-2">
                <dt className="text-neutral-500">Order ID</dt>
                <dd className="text-neutral-200 font-mono text-xs">
                  {savedOrder.orderNumber}
                </dd>
              </div>
            </dl>
            <p className="mt-4 text-sm text-neutral-500">
              Step 3 (Review) is coming soon — this draft stays saved.
            </p>
            <button
              type="button"
              onClick={reset}
              className={`mt-4 px-5 py-2.5 rounded-lg ${secondaryButtonSurface}`}
            >
              Start another order
            </button>
          </div>
        ) : currentStep === 1 ? (
          <OrderStepCustomer onCreateCustomer={onCreateCustomer} />
        ) : (
          <OrderStepConsultation />
        )}
      </div>
    </div>
  )
}
