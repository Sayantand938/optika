import { useEffect, useState } from 'react'
import { ArrowLeft } from 'lucide-react'
import { Avatar } from './Avatar'
import { CardDecor } from './CardDecor'
import { DetailRow } from './DetailRow'
import { KebabMenu } from './KebabMenu'
import { RoleBadge } from './RoleBadge'
import { useConsultantStore } from '../stores/useConsultantStore'
import { cardShadow, navyCardGradient, secondaryButtonSurface } from '../theme/surfaces'

interface ConsultantPreviewPageProps {
  id: string
  onBack: () => void
  onEdit: () => void
}

export function ConsultantPreviewPage({ id, onBack, onEdit }: ConsultantPreviewPageProps) {
  const consultants = useConsultantStore((s) => s.consultants)
  const loading = useConsultantStore((s) => s.loading)
  const loadConsultants = useConsultantStore((s) => s.loadConsultants)
  const deleteConsultant = useConsultantStore((s) => s.deleteConsultant)
  const consultant = consultants.find((c) => c.id === id)

  const [deleting, setDeleting] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (consultants.length === 0) void loadConsultants()
  }, [consultants.length, loadConsultants])

  async function handleDelete() {
    if (!consultant) return
    setDeleting(true)
    setError(null)
    try {
      await deleteConsultant(consultant.id)
      onBack()
    } catch (e) {
      setError(
        e instanceof Error ? e.message : 'Failed to delete the consultant',
      )
      setDeleting(false)
    }
  }

  if (!consultant) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading consultant…' : 'Consultant not found.'}
        </p>
        <button
          type="button"
          onClick={onBack}
          className={`px-4 py-2 rounded-lg ${secondaryButtonSurface}`}
        >
          Back to Consultants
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
          aria-label="Back to Consultants"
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
            firstName={consultant.firstName}
            lastName={consultant.lastName}
            size="lg"
          />
          <div>
            <h2 className="text-h2 font-bold text-white">
              {consultant.salutation} {consultant.firstName} {consultant.lastName}
            </h2>
            <div className="mt-1.5">
              <RoleBadge role={consultant.role} />
            </div>
          </div>
        </div>
        <div className="relative grid grid-cols-1 md:grid-cols-2 gap-x-8">
          <DetailRow label="Gender" value={consultant.gender} />
          <DetailRow
            label="Fees"
            value={`₹${consultant.fees.toLocaleString('en-IN')}`}
          />
          <DetailRow label="Phone 1" value={consultant.phone1} />
          <DetailRow label="Phone 2" value={consultant.phone2} />
          <DetailRow label="Email" value={consultant.email} />
          <DetailRow label="Address" value={consultant.address} fullWidth />
        </div>
      </div>
    </div>
  )
}
