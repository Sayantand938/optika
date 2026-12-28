import { useEffect, useState } from 'react'
import { ArrowLeft } from 'lucide-react'
import { CardDecor } from './CardDecor'
import { DetailRow } from './DetailRow'
import { KebabMenu } from './KebabMenu'
import { useFrameStore } from '../stores/useFrameStore'
import { cardShadow, navyCardGradient, secondaryButtonSurface } from '../theme/surfaces'

interface FramePreviewPageProps {
  id: string
  onBack: () => void
  onEdit: () => void
}

export function FramePreviewPage({ id, onBack, onEdit }: FramePreviewPageProps) {
  const frames = useFrameStore((s) => s.frames)
  const loading = useFrameStore((s) => s.loading)
  const loadFrames = useFrameStore((s) => s.loadFrames)
  const deleteFrame = useFrameStore((s) => s.deleteFrame)
  const frame = frames.find((f) => f.id === id)

  const [deleting, setDeleting] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => {
    if (frames.length === 0) void loadFrames()
  }, [frames.length, loadFrames])

  async function handleDelete() {
    if (!frame) return
    setDeleting(true)
    setError(null)
    try {
      await deleteFrame(frame.id)
      onBack()
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to delete the frame')
      setDeleting(false)
    }
  }

  if (!frame) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading frame…' : 'Frame not found.'}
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
          <DetailRow label="Brand Name" value={frame.brandName} />
          <DetailRow label="Model Code" value={frame.modelCode} />
          <DetailRow label="Size" value={frame.size} />
          <DetailRow label="Frame Category" value={frame.frameCategory} />
          <DetailRow label="Gender" value={frame.gender} />
          <DetailRow label="Frame Material" value={frame.frameMaterial} />
          <DetailRow label="Frame Shape" value={frame.frameShape} />
          <DetailRow label="Frame Color" value={frame.frameColor} />
          <DetailRow label="Warranty" value={frame.warranty} />
          <DetailRow label="MRP" value={`₹${frame.mrp.toLocaleString('en-IN')}`} />
          <DetailRow
            label="Offer Price"
            value={`₹${frame.offerPrice.toLocaleString('en-IN')}`}
          />
          <DetailRow label="Description" value={frame.description} fullWidth />
        </div>
      </div>
    </div>
  )
}
