import { useEffect, useState, type FormEvent } from 'react'
import { FormField } from './FormField'
import { FormSelect } from './FormSelect'
import { useLensStore } from '../stores/useLensStore'
import { useDropdownLabels } from '../stores/useDropdownLabels'
import { primaryButtonSurface, secondaryButtonSurface } from '../theme/surfaces'
import {
  type Lens,
  type LensCoating,
  type LensDraftInput,
  type LensMaterial,
  type LensType,
} from '../types'

interface LensFormPageProps {
  onDone: (saved?: Lens) => void
  editId?: string
}

const initialForm = {
  brandName: '',
  modelCode: '',
  lensType: 'Single Vision',
  lensMaterial: 'Blue Cut',
  lensCoating: 'Blue',
  lensIndex: '',
  mrp: '',
  offerPrice: '',
}

export function LensFormPage({ onDone, editId }: LensFormPageProps) {
  const lenses = useLensStore((s) => s.lenses)
  const loading = useLensStore((s) => s.loading)
  const loadLenses = useLensStore((s) => s.loadLenses)
  const createLens = useLensStore((s) => s.createLens)
  const updateLens = useLensStore((s) => s.updateLens)
  const existing = lenses.find((l) => l.id === editId)

  const [form, setForm] = useState(() =>
    existing
      ? {
          brandName: existing.brandName,
          modelCode: existing.modelCode,
          lensType: existing.lensType,
          lensMaterial: existing.lensMaterial,
          lensCoating: existing.lensCoating,
          lensIndex: String(existing.lensIndex),
          mrp: String(existing.mrp),
          offerPrice: String(existing.offerPrice),
        }
      : initialForm,
  )

  const set = (field: keyof typeof initialForm) => (value: string) =>
    setForm((f) => ({ ...f, [field]: value }))

  const [saving, setSaving] = useState(false)
  const [formError, setFormError] = useState<string | null>(null)

  const lensTypeOptions = useDropdownLabels('lens_type')
  const lensMaterialOptions = useDropdownLabels('lens_material')
  const lensCoatingOptions = useDropdownLabels('lens_coating')

  useEffect(() => {
    if (lenses.length === 0) void loadLenses()
  }, [lenses.length, loadLenses])

  // Derived description — auto-fills live as properties are chosen,
  // joined with middots. Lens index is padded to 2 decimals to match
  // the engine's derived format.
  const lensIndexNum = parseFloat(form.lensIndex)
  const description = [
    form.brandName.trim(),
    form.modelCode.trim(),
    form.lensType,
    form.lensMaterial,
    form.lensCoating,
    form.lensIndex.trim()
      ? isNaN(lensIndexNum)
        ? form.lensIndex.trim()
        : lensIndexNum.toFixed(2)
      : '',
  ]
    .filter((s) => s.length > 0)
    .join(' · ')

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    // Description is derived by the engine — never sent in the draft.
    const draft: LensDraftInput = {
      brandName: form.brandName.trim(),
      modelCode: form.modelCode.trim(),
      lensType: form.lensType as LensType,
      lensMaterial: form.lensMaterial as LensMaterial,
      lensCoating: form.lensCoating as LensCoating,
      lensIndex: parseFloat(form.lensIndex),
      mrp: parseFloat(form.mrp),
      offerPrice: parseFloat(form.offerPrice),
    }
    setSaving(true)
    setFormError(null)
    try {
      const saved = existing
        ? await updateLens(existing.id, draft)
        : await createLens(draft)
      onDone(saved)
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Failed to save the lens',
      )
      setSaving(false)
    }
  }

  if (editId && !existing) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading lens…' : 'Lens not found.'}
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
          {existing ? 'Edit Lens' : 'Add Lens'}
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
              placeholder="Essilor"
            />
            <FormField
              label="Model Code"
              value={form.modelCode}
              onChange={set('modelCode')}
              required
              placeholder="ES-2000"
            />
            <FormSelect
              label="Lens Type"
              value={form.lensType}
              onChange={set('lensType')}
              options={lensTypeOptions}
            />
            <FormSelect
              label="Lens Material"
              value={form.lensMaterial}
              onChange={set('lensMaterial')}
              options={lensMaterialOptions}
            />
            <FormSelect
              label="Lens Coating"
              value={form.lensCoating}
              onChange={set('lensCoating')}
              options={lensCoatingOptions}
            />
            <FormField
              label="Lens Index"
              type="number"
              value={form.lensIndex}
              onChange={set('lensIndex')}
              required
              min={0.01}
              step={0.01}
              placeholder="1.67"
            />
            <FormField
              label="MRP"
              type="number"
              value={form.mrp}
              onChange={set('mrp')}
              required
              min={0.01}
              step={0.01}
              placeholder="4500"
            />
            <FormField
              label="Offer Price"
              type="number"
              value={form.offerPrice}
              onChange={set('offerPrice')}
              required
              min={0}
              step={0.01}
              placeholder="3600"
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
                  : 'Save Lens'}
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
