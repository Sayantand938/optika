import { useEffect, type ReactNode } from 'react'
import { CheckCircle2 } from 'lucide-react'
import { WizardCard } from './WizardCard'
import { WizardActions } from './WizardActions'
import { useOrderStore } from '../stores/useOrderStore'
import { useOrderConsultationStore } from '../stores/useOrderConsultationStore'
import { useFrameStore } from '../stores/useFrameStore'
import { useLensStore } from '../stores/useLensStore'
import {
  chipStrongSurface,
  chipSubtleSurface,
  primaryButtonSurface,
  secondaryButtonSurface,
} from '../theme/surfaces'
import { formatINR, formatPrescription } from '../stores/orderUtils'
import type { PaymentMethod } from '../types'

const METHOD_LABELS: Record<PaymentMethod, string> = {
  cash: 'Cash',
  upi: 'UPI',
  card: 'Card',
}

interface OrderStepSummaryProps {
  /** Resets every wizard store and returns to step 1. */
  onStartAnother: () => void
}

function SummarySection({
  title,
  children,
}: {
  title: string
  children: ReactNode
}) {
  return (
    <section className="rounded-lg border border-navy-800 p-4">
      <h4 className="mb-3 text-sm font-medium text-neutral-300">{title}</h4>
      <dl className="grid grid-cols-1 sm:grid-cols-2 gap-x-4 gap-y-2 text-sm">
        {children}
      </dl>
    </section>
  )
}

function SummaryRow({ label, value }: { label: string; value: ReactNode }) {
  return (
    <div>
      <dt className="text-neutral-500">{label}</dt>
      <dd className="text-neutral-200">{value}</dd>
    </div>
  )
}

// Wizard step 5: read-only summary of the whole order plus the Confirm
// button (draft -> confirmed, permanent). After confirming, shows the
// success state instead.
export function OrderStepSummary({ onStartAnother }: OrderStepSummaryProps) {
  const order = useOrderStore((s) => s.order)
  const customers = useOrderStore((s) => s.customers)
  const submitting = useOrderStore((s) => s.submitting)
  const error = useOrderStore((s) => s.error)
  const confirmOrder = useOrderStore((s) => s.confirmOrder)
  const consultants = useOrderConsultationStore((s) => s.consultants)
  const frames = useFrameStore((s) => s.frames)
  const lenses = useLensStore((s) => s.lenses)
  const loadFrames = useFrameStore((s) => s.loadFrames)
  const loadLenses = useLensStore((s) => s.loadLenses)

  useEffect(() => {
    void loadFrames()
    void loadLenses()
  }, [loadFrames, loadLenses])

  if (!order) {
    return (
      <WizardCard title="Summary">
        <p className="text-sm text-neutral-500">
          No draft order — please complete the earlier steps.
        </p>
      </WizardCard>
    )
  }

  if (order.status === 'confirmed') {
    return (
      <WizardCard title="Order confirmed">
        <div className="flex items-center gap-3">
          <CheckCircle2 className="w-8 h-8 text-green-400" />
          <div>
            <p className="text-lg font-semibold text-white">
              Order {order.orderNumber} confirmed
            </p>
            <p className="text-sm text-neutral-500">
              This order is now a permanent record — it can no longer be
              edited or deleted.
            </p>
          </div>
        </div>
        <button
          type="button"
          onClick={onStartAnother}
          className={`mt-6 px-5 py-2.5 rounded-lg ${secondaryButtonSurface}`}
        >
          Start another order
        </button>
      </WizardCard>
    )
  }

  const customer = customers.find((c) => c.id === order.customerId)
  const consultant = order.consultantId
    ? consultants.find((c) => c.id === order.consultantId)
    : undefined

  function productLabel(productId: string): string {
    const frame = frames.find((f) => f.id === productId)
    if (frame) return `${frame.brandName} ${frame.modelCode}`
    const lens = lenses.find((l) => l.id === productId)
    if (lens) return `${lens.brandName} ${lens.modelCode}`
    return 'Catalogue item'
  }

  return (
    <WizardCard
      title="Review & confirm"
      description="Check everything below — confirming makes the order permanent."
    >
      <div className="flex flex-col gap-4">
        <SummarySection title="Customer & order">
          <SummaryRow
            label="Customer"
            value={
              customer
                ? `${customer.firstName} ${customer.lastName}`
                : order.customerId
            }
          />
          <SummaryRow label="Order ID" value={order.orderNumber} />
          <SummaryRow label="Order date" value={order.orderDate} />
          <SummaryRow
            label="Priority"
            value={
              <span
                className={`px-2.5 py-0.5 rounded-full text-xs ${
                  order.priority === 'urgent'
                    ? chipStrongSurface
                    : chipSubtleSurface
                }`}
              >
                {order.priority}
              </span>
            }
          />
          {order.notes && (
            <div className="sm:col-span-2">
              <SummaryRow label="Notes" value={order.notes} />
            </div>
          )}
        </SummarySection>

        <SummarySection title="Consultation & prescription">
          <SummaryRow
            label="Consultation"
            value={
              order.consultantId
                ? `${consultant ? `${consultant.salutation} ${consultant.firstName} ${consultant.lastName}` : order.consultantId} — ${order.consultationDate}`
                : 'Walk-in (no consultant)'
            }
          />
          <SummaryRow label="Status" value={order.status} />
          {order.prescription && (
            <div className="sm:col-span-2">
              <SummaryRow
                label="Prescription"
                value={
                  <span className="font-mono text-xs">
                    {formatPrescription(order.prescription)}
                  </span>
                }
              />
            </div>
          )}
        </SummarySection>

        <SummarySection title={`Items (${order.items.length})`}>
          {order.items.length === 0 ? (
            <p className="text-sm text-neutral-500 sm:col-span-2">
              No items on this order.
            </p>
          ) : (
            order.items.map((item) => (
              <SummaryRow
                key={item.id}
                label={`${productLabel(item.productId)} × ${item.quantity}`}
                value={formatINR(item.lineTotal)}
              />
            ))
          )}
          <SummaryRow
            label="Total"
            value={<span className="font-semibold">{formatINR(order.totalAmount)}</span>}
          />
        </SummarySection>

        <SummarySection title="Billing">
          <SummaryRow label="Discount" value={formatINR(order.discount)} />
          <SummaryRow label="Advance paid" value={formatINR(order.advance)} />
          <SummaryRow
            label="Payment method"
            value={
              order.paymentMethod ? METHOD_LABELS[order.paymentMethod] : '—'
            }
          />
          <SummaryRow
            label="Balance due"
            value={
              <span className="font-semibold">{formatINR(order.balanceDue)}</span>
            }
          />
        </SummarySection>
      </div>

      <WizardActions
        error={error}
        hint="Confirming makes this order permanent — it can no longer be edited or deleted."
      >
        <button
          type="button"
          onClick={() => void confirmOrder()}
          disabled={submitting}
          className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
        >
          {submitting ? 'Confirming…' : 'Confirm order'}
        </button>
      </WizardActions>
    </WizardCard>
  )
}
