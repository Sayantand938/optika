import { useEffect, useState } from 'react'
import { ArrowLeft } from 'lucide-react'
import { CardDecor } from './CardDecor'
import { DetailRow } from './DetailRow'
import { KebabMenu } from './KebabMenu'
import { useLensStore } from '../stores/useLensStore'
import { cardShadow, navyCardGradient, secondaryButtonSurface } from '../theme/surfaces'

interface LensPreviewPageProps {
  id: string
  onBack: () => void
  onEdit: () => void
}

export function LensPreviewPage({ id, onBack, onEdit }: LensPreviewPageProps) {
  const lenses = useLensStore((s) => s.lenses)
  const loading = useLensStore((s) => s.loading)
  const loadLenses = useLensStore((s) => s.loadLenses)
  const deleteLens = useLensStore((s) => s.deleteLens)
  const lens = lenses.find((l) => l.id === id)

  const [deleting, setDeleting] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (lenses.length === 0) void loadLenses()
  }, [lenses.length, loadLenses])

  async function handleDelete() {
    if (!lens) return
    setDeleting(true)
    setError(null)
    try {
      await deleteLens(lens.id)
      onBack()
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to delete the lens')
      setDeleting(false)
    }
  }

  if (!lens) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading lens…' : 'Lens not found.'}
        </p>
        <button
          type="button"
          onClick={onBack}
          className={`px-4 py-2 rounded-lg ${secondaryButtonSurface}`}
        >
          Back to Products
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
          aria-label="Back to Products"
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
        <div className="relative grid grid-cols-1 md:grid-cols-2 gap-x-8">
          <DetailRow label="Brand Name" value={lens.brandName} />
          <DetailRow label="Model Code" value={lens.modelCode} />
          <DetailRow label="Lens Type" value={lens.lensType} />
          <DetailRow label="Lens Material" value={lens.lensMaterial} />
          <DetailRow label="Lens Coating" value={lens.lensCoating} />
          <DetailRow label="Lens Index" value={lens.lensIndex.toFixed(2)} />
          <DetailRow label="MRP" value={`₹${lens.mrp.toLocaleString('en-IN')}`} />
          <DetailRow
            label="Offer Price"
            value={`₹${lens.offerPrice.toLocaleString('en-IN')}`}
          />
          <DetailRow label="Description" value={lens.description} fullWidth />
        </div>
      </div>
    </div>
  )
}
