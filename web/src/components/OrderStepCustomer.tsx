import { useEffect, type FormEvent } from 'react'
import { FormField } from './FormField'
import { CustomerCombobox } from './CustomerCombobox'
import { useOrderStore } from '../stores/useOrderStore'
import { inputFieldSurface, primaryButtonSurface } from '../theme/surfaces'

interface OrderStepCustomerProps {
  /** Called with the combobox search text when the user chooses to
   *  create a new customer mid-wizard. */
  onCreateCustomer: (query: string) => void
}

function todayStr(): string {
  const d = new Date()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${m}-${day}`
}

const idInputClass = `${inputFieldSurface} px-3 py-2.5 text-white placeholder-neutral-600`

// Wizard step 1: choose the customer, order date, and the client-facing
// order ID (PREFIX-SEQ). Next persists a draft via POST /api/v1/orders.
export function OrderStepCustomer({ onCreateCustomer }: OrderStepCustomerProps) {
  const customers = useOrderStore((s) => s.customers)
  const loadingCustomers = useOrderStore((s) => s.loadingCustomers)
  const customerId = useOrderStore((s) => s.customerId)
  const orderDate = useOrderStore((s) => s.orderDate)
  const notes = useOrderStore((s) => s.notes)
  const orderPrefix = useOrderStore((s) => s.orderPrefix)
  const orderSeq = useOrderStore((s) => s.orderSeq)
  const submitting = useOrderStore((s) => s.submitting)
  const error = useOrderStore((s) => s.error)
  const loadCustomers = useOrderStore((s) => s.loadCustomers)
  const loadNextSeq = useOrderStore((s) => s.loadNextSeq)
  const setCustomerId = useOrderStore((s) => s.setCustomerId)
  const setOrderDate = useOrderStore((s) => s.setOrderDate)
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
    <form onSubmit={handleSubmit}>
      <div className="flex flex-col gap-4">
        <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
          <div className="flex flex-col gap-1.5">
            <span className="text-sm text-neutral-400">
              Order ID <span className="text-neutral-400">*</span>
            </span>
            <div className="flex items-center gap-2">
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
            label="Order Date"
            type="date"
            value={orderDate}
            onChange={setOrderDate}
            required
            max={todayStr()}
          />
        </div>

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

        <FormField
          label="Notes"
          value={notes}
          onChange={setNotes}
          multiline
          fullWidth
          placeholder="Optional — e.g. prefers morning pickup"
        />
      </div>

      {error && <p className="mt-4 text-sm text-red-400">{error}</p>}

      <div className="mt-6 flex items-center gap-3">
        <button
          type="submit"
          disabled={submitting || loadingCustomers}
          className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
        >
          {submitting ? 'Saving…' : 'Next →'}
        </button>
        <span className="text-xs text-neutral-500">
          Saves a draft order — you can continue it later.
        </span>
      </div>
    </form>
  )
}
