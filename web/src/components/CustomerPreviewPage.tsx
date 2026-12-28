import { useEffect, useState } from 'react'
import { ArrowLeft } from 'lucide-react'
import { Avatar } from './Avatar'
import { CardDecor } from './CardDecor'
import { DetailRow } from './DetailRow'
import { KebabMenu } from './KebabMenu'
import { Pill } from './Pill'
import { useCustomerStore } from '../stores/useCustomerStore'
import { cardShadow, navyCardGradient, secondaryButtonSurface } from '../theme/surfaces'

interface CustomerPreviewPageProps {
  id: string
  onBack: () => void
  onEdit: () => void
}

export function CustomerPreviewPage({ id, onBack, onEdit }: CustomerPreviewPageProps) {
  const customers = useCustomerStore((s) => s.customers)
  const loading = useCustomerStore((s) => s.loading)
  const loadCustomers = useCustomerStore((s) => s.loadCustomers)
  const deleteCustomer = useCustomerStore((s) => s.deleteCustomer)
  const customer = customers.find((c) => c.id === id)

  const [deleting, setDeleting] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (customers.length === 0) void loadCustomers()
  }, [customers.length, loadCustomers])

  async function handleDelete() {
    if (!customer) return
    setDeleting(true)
    setError(null)
    try {
      await deleteCustomer(customer.id)
      onBack()
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to delete the customer')
      setDeleting(false)
    }
  }

  if (!customer) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading customer…' : 'Customer not found.'}
        </p>
        <button
          type="button"
          onClick={onBack}
          className={`px-4 py-2 rounded-lg ${secondaryButtonSurface}`}
        >
          Back to Customers
        </button>
      </div>
    )
  }

  return (
    <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
      <div className="flex items-center justify-between mb-6">
        <button
          type="button"
          onClick={onBack}
          aria-label="Back to Customers"
          className="p-2 rounded-lg text-neutral-200 hover:bg-navy-800 transition-colors"
        >
          <ArrowLeft className="w-6 h-6" />
        </button>
        <KebabMenu onEdit={onEdit} onDelete={() => void handleDelete()} />
      </div>

      {error && <p className="mb-4 text-sm text-red-400">{error}</p>}
      {deleting && <p className="mb-4 text-sm text-neutral-500">Deleting…</p>}

      <div className={`relative overflow-hidden rounded-xl ${navyCardGradient} ${cardShadow} p-4 md:p-6`}>
        <CardDecor />
        <div className="relative flex items-center gap-4 mb-6">
          <Avatar
            firstName={customer.firstName}
            lastName={customer.lastName}
            size="lg"
          />
          <div>
            <h2 className="text-h2 font-bold text-white">
              {customer.salutation} {customer.firstName} {customer.lastName}
            </h2>
            <div className="mt-1.5">
              <Pill label={customer.ageGroup} />
            </div>
          </div>
        </div>
        <div className="relative grid grid-cols-1 md:grid-cols-2 gap-x-8">
          <DetailRow label="Gender" value={customer.gender} />
          <DetailRow label="Phone 1" value={customer.phone1} />
          <DetailRow label="Phone 2" value={customer.phone2} />
          <DetailRow label="Email" value={customer.email} />
          <DetailRow label="Address" value={customer.address} fullWidth />
        </div>
      </div>
    </div>
  )
}
