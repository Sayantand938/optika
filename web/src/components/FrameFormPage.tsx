import { useEffect, useState, type FormEvent } from 'react'
import { FormField } from './FormField'
import { FormSelect } from './FormSelect'
import { useFrameStore } from '../stores/useFrameStore'
import { useDropdownLabels } from '../stores/useDropdownLabels'
import { primaryButtonSurface, secondaryButtonSurface } from '../theme/surfaces'
import {
  type Frame,
  type FrameCategory,
  type FrameColor,
  type FrameDraftInput,
  type FrameMaterial,
  type FrameShape,
  type Gender,
  type WarrantyPeriod,
} from '../types'

interface FrameFormPageProps {
  onDone: (saved?: Frame) => void
  editId?: string
}

const initialForm = {
  brandName: '',
  modelCode: '',
  size: '',
  frameCategory: 'Frame',
  gender: 'Male',
  frameMaterial: 'Plastic',
  frameShape: 'Square',
  frameColor: 'Red',
  warranty: '3M',
  mrp: '',
  offerPrice: '',
}

export function FrameFormPage({ onDone, editId }: FrameFormPageProps) {
  const frames = useFrameStore((s) => s.frames)
  const loading = useFrameStore((s) => s.loading)
  const loadFrames = useFrameStore((s) => s.loadFrames)
  const createFrame = useFrameStore((s) => s.createFrame)
  const updateFrame = useFrameStore((s) => s.updateFrame)
  const existing = frames.find((f) => f.id === editId)

  const [form, setForm] = useState(() =>
    existing
      ? {
          brandName: existing.brandName,
          modelCode: existing.modelCode,
          size: existing.size,
          frameCategory: existing.frameCategory,
          gender: existing.gender,
          frameMaterial: existing.frameMaterial,
          frameShape: existing.frameShape,
          frameColor: existing.frameColor,
          warranty: existing.warranty,
          mrp: String(existing.mrp),
          offerPrice: String(existing.offerPrice),
        }
      : initialForm,
  )

  const set = (field: keyof typeof initialForm) => (value: string) =>
    setForm((f) => ({ ...f, [field]: value }))

  const [saving, setSaving] = useState(false)
  const [formError, setFormError] = useState<string | null>(null)

  const frameCategoryOptions = useDropdownLabels('frame_category')
  const genderOptions = useDropdownLabels('gender')
  const frameMaterialOptions = useDropdownLabels('frame_material')
  const frameShapeOptions = useDropdownLabels('frame_shape')
  const frameColorOptions = useDropdownLabels('frame_color')
  const warrantyOptions = useDropdownLabels('warranty')

  useEffect(() => {
    if (frames.length === 0) void loadFrames()
  }, [frames.length, loadFrames])

  // Derived description — auto-fills live as properties are chosen,
  // joined with middots. Never stored separately from its properties.
  const description = [
    form.brandName.trim(),
    form.modelCode.trim(),
    form.size.trim(),
    form.frameCategory,
    form.gender,
    form.frameMaterial,
    form.frameShape,
    form.frameColor,
    form.warranty,
  ]
    .filter((s) => s.length > 0)
    .join(' · ')

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    // Description is derived by the engine — never sent in the draft.
    const draft: FrameDraftInput = {
      brandName: form.brandName.trim(),
      modelCode: form.modelCode.trim(),
      size: form.size.trim(),
      frameCategory: form.frameCategory as FrameCategory,
      gender: form.gender as Gender,
      frameMaterial: form.frameMaterial as FrameMaterial,
      frameShape: form.frameShape as FrameShape,
      frameColor: form.frameColor as FrameColor,
      warranty: form.warranty as WarrantyPeriod,
      mrp: parseFloat(form.mrp),
      offerPrice: parseFloat(form.offerPrice),
    }
    setSaving(true)
    setFormError(null)
    try {
      const saved = existing
        ? await updateFrame(existing.id, draft)
        : await createFrame(draft)
      onDone(saved)
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Failed to save the frame',
      )
      setSaving(false)
    }
  }

  if (editId && !existing) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading frame…' : 'Frame not found.'}
        </p>
        <button
          type="button"
          onClick={() => onDone()}
          className={`px-4 py-2 rounded-lg ${secondaryButtonSurface}`}
        >
          Back
        </button>
      </div>
    )
  }

  return (
    <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
      <div className="max-w-3xl">
        <h2 className="text-2xl font-bold text-white mb-1">
          {existing ? 'Edit Frame' : 'Add Frame'}
        </h2>
        <p className="text-neutral-500 text-sm mb-6">
          Fields marked <span className="text-neutral-400">*</span> are required
        </p>

        <form onSubmit={handleSubmit}>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <FormField
              label="Brand Name"
              value={form.brandName}
              onChange={set('brandName')}
              required
              placeholder="Titan"
            />
            <FormField
              label="Model Code"
              value={form.modelCode}
              onChange={set('modelCode')}
              required
              placeholder="TT-1024"
            />
            <FormField
              label="Size"
              value={form.size}
              onChange={set('size')}
              required
              placeholder="52-18-145"
            />
            <FormSelect
              label="Frame Category"
              value={form.frameCategory}
              onChange={set('frameCategory')}
              options={frameCategoryOptions}
            />
            <FormSelect
              label="Gender"
              value={form.gender}
              onChange={set('gender')}
              options={genderOptions}
            />
            <FormSelect
              label="Frame Material"
              value={form.frameMaterial}
              onChange={set('frameMaterial')}
              options={frameMaterialOptions}
            />
            <FormSelect
              label="Frame Shape"
              value={form.frameShape}
              onChange={set('frameShape')}
              options={frameShapeOptions}
            />
            <FormSelect
              label="Frame Color"
              value={form.frameColor}
              onChange={set('frameColor')}
              options={frameColorOptions}
            />
            <FormSelect
              label="Warranty"
              value={form.warranty}
              onChange={set('warranty')}
              options={warrantyOptions}
            />
            <FormField
              label="MRP"
              type="number"
              value={form.mrp}
              onChange={set('mrp')}
              required
              min={0.01}
              step={0.01}
              placeholder="2500"
            />
            <FormField
              label="Offer Price"
              type="number"
              value={form.offerPrice}
              onChange={set('offerPrice')}
              required
              min={0}
              step={0.01}
              placeholder="1999"
            />
            <FormField
              label="Description"
              value={description}
              onChange={() => {}}
              readOnly
              fullWidth
              placeholder="Auto-fills from the properties above"
            />
          </div>

          {formError && (
            <p className="mt-4 text-sm text-red-400">{formError}</p>
          )}

          <div className="mt-6 flex gap-3">
            <button
              type="submit"
              disabled={saving}
              className={`flex-1 md:flex-none px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
            >
              {saving
                ? 'Saving…'
                : existing
                  ? 'Save Changes'
                  : 'Save Frame'}
            </button>
            <button
              type="button"
              onClick={() => onDone()}
              className={`flex-1 md:flex-none px-5 py-2.5 rounded-lg ${secondaryButtonSurface}`}
            >
              Cancel
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
