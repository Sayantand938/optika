import { useEffect, type FormEvent } from 'react'
import { FormField } from './FormField'
import { CustomerCombobox } from './CustomerCombobox'
import { WizardCard } from './WizardCard'
import { WizardActions } from './WizardActions'
import { useOrderStore } from '../stores/useOrderStore'
import { useDropdownLabels } from '../stores/useDropdownLabels'
import { inputFieldSurface, primaryButtonSurface } from '../theme/surfaces'
import { type OrderPriority } from '../types'
import { todayStr } from '../stores/orderUtils'

interface OrderStepCustomerProps {
  /** Called with the combobox search text when the user chooses to
   *  create a new customer mid-wizard. */
  onCreateCustomer: (query: string) => void
}

const idInputClass = `${inputFieldSurface} px-3 py-2.5 text-white placeholder-neutral-600`

const PRIORITY_LABELS: Record<OrderPriority, string> = {
  normal: 'Normal',
  urgent: 'Urgent',
}

// Wizard step 1: choose the customer, order date, priority, and the
// client-facing order ID (PREFIX-SEQ). Next persists a draft via
// POST /api/v1/orders.
export function OrderStepCustomer({ onCreateCustomer }: OrderStepCustomerProps) {
  const priorityOptions = useDropdownLabels('order_priority')
  const customers = useOrderStore((s) => s.customers)
  const loadingCustomers = useOrderStore((s) => s.loadingCustomers)
  const customerId = useOrderStore((s) => s.customerId)
  const orderDate = useOrderStore((s) => s.orderDate)
  const priority = useOrderStore((s) => s.priority)
  const notes = useOrderStore((s) => s.notes)
  const orderPrefix = useOrderStore((s) => s.orderPrefix)
  const orderSeq = useOrderStore((s) => s.orderSeq)
  const submitting = useOrderStore((s) => s.submitting)
  const error = useOrderStore((s) => s.error)
  const loadCustomers = useOrderStore((s) => s.loadCustomers)
  const loadNextSeq = useOrderStore((s) => s.loadNextSeq)
  const setCustomerId = useOrderStore((s) => s.setCustomerId)
  const setOrderDate = useOrderStore((s) => s.setOrderDate)
  const setPriority = useOrderStore((s) => s.setPriority)
  const setNotes = useOrderStore((s) => s.setNotes)
  const setOrderPrefix = useOrderStore((s) => s.setOrderPrefix)
  const setOrderSeq = useOrderStore((s) => s.setOrderSeq)
  const submitStepOne = useOrderStore((s) => s.submitStepOne)

  useEffect(() => {
    void loadCustomers()
    void loadNextSeq()
  }, [loadCustomers, loadNextSeq])

  function handleSubmit(e: FormEvent) {
    e.preventDefault()
    void submitStepOne()
  }

  const prefixPreview = orderPrefix.trim() || 'ABC'
  const seqPreview = orderSeq.trim() || '…'

  return (
    <WizardCard
      title="Customer & order details"
      description="Who this order is for, when it was placed, and how urgent it is."
    >
      <form onSubmit={handleSubmit}>
        <div className="flex flex-col gap-4">
          <label className="flex flex-col gap-1.5">
            <span className="text-sm text-neutral-400">
              Customer <span className="text-neutral-400">*</span>
            </span>
            <CustomerCombobox
              customers={customers}
              value={customerId}
              onChange={setCustomerId}
              onCreateNew={onCreateCustomer}
              disabled={loadingCustomers}
              placeholder={
                loadingCustomers ? 'Loading customers…' : 'Search customers…'
              }
            />
          </label>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <FormField
              label="Order Date"
              type="date"
              value={orderDate}
              onChange={setOrderDate}
              required
              max={todayStr()}
            />

            <div className="flex flex-col gap-1.5">
              <span className="text-sm text-neutral-400">Priority</span>
              <div className="flex gap-2">
                {priorityOptions.map((p) => (
                  <button
                    key={p}
                    type="button"
                    onClick={() => setPriority(p)}
                    aria-pressed={priority === p}
                    className={`flex-1 rounded-lg px-3 py-2.5 text-sm font-medium transition-colors ${
                      priority === p
                        ? 'bg-navy-700 text-white shadow-md shadow-black/40'
                        : 'border border-navy-800 text-neutral-400 hover:bg-navy-800'
                    }`}
                  >
                    {PRIORITY_LABELS[p] ?? p}
                  </button>
                ))}
              </div>
            </div>
          </div>

          <div className="flex flex-col gap-1.5">
            <span className="text-sm text-neutral-400">
              Order ID <span className="text-neutral-400">*</span>
            </span>
            <div className="flex flex-wrap items-center gap-2">
              <input
                value={orderPrefix}
                onChange={(e) => setOrderPrefix(e.target.value)}
                onBlur={() => void loadNextSeq()}
                placeholder="ABC"
                aria-label="Order ID prefix"
                className={`${idInputClass} w-24`}
              />
              <span className="text-neutral-500">-</span>
              <input
                value={orderSeq}
                onChange={(e) => setOrderSeq(e.target.value)}
                placeholder="auto"
                inputMode="numeric"
                aria-label="Order ID number"
                className={`${idInputClass} w-20`}
              />
              <span className="text-sm text-neutral-400 font-mono">
                {prefixPreview}-{seqPreview}
              </span>
            </div>
            <span className="text-xs text-neutral-600">
              Number auto-fills from the last order with this prefix — edit
              either part, or clear the number to auto-assign on save.
            </span>
          </div>

          <FormField
            label="Notes"
            value={notes}
            onChange={setNotes}
            multiline
            fullWidth
            placeholder="Optional — e.g. prefers morning pickup"
          />
        </div>

        <WizardActions
          error={error}
          hint="Saves a draft order — you can continue it later."
        >
          <button
            type="submit"
            disabled={submitting || loadingCustomers}
            className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
          >
            {submitting ? 'Saving…' : 'Next →'}
          </button>
        </WizardActions>
      </form>
    </WizardCard>
  )
}
