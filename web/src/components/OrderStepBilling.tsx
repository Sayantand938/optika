import { useEffect, type FormEvent } from 'react'
import { WizardCard } from './WizardCard'
import { WizardActions } from './WizardActions'
import { useOrderStore } from '../stores/useOrderStore'
import { useOrderBillingStore } from '../stores/useOrderBillingStore'
import { useDropdownLabels } from '../stores/useDropdownLabels'
import {
  inputFieldSurface,
  primaryButtonSurface,
} from '../theme/surfaces'
import { formatINR } from '../stores/orderUtils'
import { type PaymentMethod } from '../types'

const METHOD_LABELS: Record<PaymentMethod, string> = {
  cash: 'Cash',
  upi: 'UPI',
  card: 'Card',
}

const inputClass = `w-full ${inputFieldSurface} px-3 py-2.5 text-white placeholder-neutral-600`

// Wizard step 4: billing. The total comes from the server (sum of the
// item lines); discount, advance and payment method are edited here and
// the balance due is derived — live preview below, validated server-side
// on submit.
export function OrderStepBilling() {
  const paymentMethodOptions = useDropdownLabels('payment_method')
  const order = useOrderStore((s) => s.order)
  const discount = useOrderBillingStore((s) => s.discount)
  const advance = useOrderBillingStore((s) => s.advance)
  const paymentMethod = useOrderBillingStore((s) => s.paymentMethod)
  const submitting = useOrderBillingStore((s) => s.submitting)
  const error = useOrderBillingStore((s) => s.error)
  const setDiscount = useOrderBillingStore((s) => s.setDiscount)
  const setAdvance = useOrderBillingStore((s) => s.setAdvance)
  const setPaymentMethod = useOrderBillingStore((s) => s.setPaymentMethod)
  const prefillFromOrder = useOrderBillingStore((s) => s.prefillFromOrder)
  const submitBilling = useOrderBillingStore((s) => s.submitBilling)

  // Prefill when (re-)entering the step for a given draft.
  const orderId = order?.id
  useEffect(() => {
    if (order) prefillFromOrder(order)
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [orderId])

  function handleSubmit(e: FormEvent) {
    e.preventDefault()
    void submitBilling()
  }

  const total = order?.totalAmount ?? 0
  const discountNum = Number(discount) || 0
  const advanceNum = Number(advance) || 0
  const balance = total - discountNum - advanceNum

  return (
    <WizardCard
      title="Billing"
      description="The total is computed from the order lines — record the discount, the advance paid now, and how the customer pays."
    >
      <form onSubmit={handleSubmit}>
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
          <div className="rounded-lg border border-navy-800 p-4">
            <h4 className="mb-3 text-sm font-medium text-neutral-300">
              Order total
            </h4>
            <ul className="flex flex-col gap-1.5 text-sm">
              {(order?.items ?? []).map((item) => (
                <li key={item.id} className="flex justify-between gap-2">
                  <span className="text-neutral-400">
                    {item.productType} × {item.quantity}
                  </span>
                  <span className="text-neutral-200">
                    {formatINR(item.lineTotal)}
                  </span>
                </li>
              ))}
              {(order?.items ?? []).length === 0 && (
                <li className="text-neutral-500">No items on this order.</li>
              )}
            </ul>
            <div className="mt-3 flex justify-between border-t border-navy-800 pt-3">
              <span className="text-sm text-neutral-400">Total</span>
              <span className="font-semibold text-white">
                {formatINR(total)}
              </span>
            </div>
          </div>

          <div className="flex flex-col gap-4">
            <label className="flex flex-col gap-1.5">
              <span className="text-sm text-neutral-400">
                Discount <span className="text-xs text-neutral-600">(optional)</span>
              </span>
              <input
                type="number"
                min={0}
                value={discount}
                onChange={(e) => setDiscount(e.target.value)}
                placeholder="0"
                className={inputClass}
              />
            </label>
            <label className="flex flex-col gap-1.5">
              <span className="text-sm text-neutral-400">
                Advance paid now{' '}
                <span className="text-xs text-neutral-600">(optional)</span>
              </span>
              <input
                type="number"
                min={0}
                value={advance}
                onChange={(e) => setAdvance(e.target.value)}
                placeholder="0"
                className={inputClass}
              />
            </label>
            <label className="flex flex-col gap-1.5">
              <span className="text-sm text-neutral-400">
                Payment method <span className="text-neutral-400">*</span>
              </span>
              <select
                value={paymentMethod}
                onChange={(e) =>
                  setPaymentMethod(e.target.value as PaymentMethod | '')
                }
                required
                className={inputClass}
              >
                <option value="" disabled>
                  Choose a method
                </option>
                {paymentMethodOptions.map((m) => (
                  <option key={m} value={m}>
                    {METHOD_LABELS[m] ?? m}
                  </option>
                ))}
              </select>
            </label>
            <div className="flex items-center justify-between rounded-lg bg-white/[0.04] px-4 py-3">
              <span className="text-sm text-neutral-400">Balance due</span>
              <span
                className={`text-lg font-semibold ${
                  balance < 0 ? 'text-red-300' : 'text-white'
                }`}
              >
                {formatINR(balance)}
              </span>
            </div>
          </div>
        </div>

        <WizardActions
          error={error}
          hint="Balance due = total − discount − advance."
        >
          <button
            type="submit"
            disabled={submitting}
            className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
          >
            {submitting ? 'Saving…' : 'Next →'}
          </button>
        </WizardActions>
      </form>
    </WizardCard>
  )
}
