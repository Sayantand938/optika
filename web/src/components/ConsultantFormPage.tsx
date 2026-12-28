import { useEffect, useState, type FormEvent } from 'react'
import { FormField } from './FormField'
import { FormSelect } from './FormSelect'
import { useConsultantStore } from '../stores/useConsultantStore'
import { useDropdownLabels } from '../stores/useDropdownLabels'
import { primaryButtonSurface, secondaryButtonSurface } from '../theme/surfaces'
import {
  type Consultant,
  type ConsultantDraftInput,
  type ConsultantRole,
  type Gender,
  type Salutation,
} from '../types'

interface ConsultantFormPageProps {
  onDone: (saved?: Consultant) => void
  editId?: string
}

const initialForm = {
  salutation: 'Dr.',
  firstName: '',
  lastName: '',
  gender: 'Male',
  role: 'Optometrist',
  phone1: '',
  phone2: '',
  email: '',
  address: '',
  fees: '',
}

export function ConsultantFormPage({ onDone, editId }: ConsultantFormPageProps) {
  const consultants = useConsultantStore((s) => s.consultants)
  const loading = useConsultantStore((s) => s.loading)
  const loadConsultants = useConsultantStore((s) => s.loadConsultants)
  const createConsultant = useConsultantStore((s) => s.createConsultant)
  const updateConsultant = useConsultantStore((s) => s.updateConsultant)
  const existing = consultants.find((c) => c.id === editId)

  const [form, setForm] = useState(() =>
    existing
      ? {
          salutation: existing.salutation,
          firstName: existing.firstName,
          lastName: existing.lastName,
          gender: existing.gender,
          role: existing.role,
          phone1: existing.phone1,
          phone2: existing.phone2 ?? '',
          email: existing.email ?? '',
          address: existing.address ?? '',
          fees: String(existing.fees),
        }
      : initialForm,
  )

  const set = (field: keyof typeof initialForm) => (value: string) =>
    setForm((f) => ({ ...f, [field]: value }))

  const [saving, setSaving] = useState(false)
  const [formError, setFormError] = useState<string | null>(null)

  const salutationOptions = useDropdownLabels('salutation')
  const genderOptions = useDropdownLabels('gender')
  const roleOptions = useDropdownLabels('role')

  useEffect(() => {
    if (consultants.length === 0) void loadConsultants()
  }, [consultants.length, loadConsultants])

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    const draft: ConsultantDraftInput = {
      salutation: form.salutation as Salutation,
      firstName: form.firstName.trim(),
      lastName: form.lastName.trim(),
      gender: form.gender as Gender,
      role: form.role as ConsultantRole,
      phone1: form.phone1.trim(),
      phone2: form.phone2.trim() || undefined,
      email: form.email.trim() || undefined,
      address: form.address.trim() || undefined,
      fees: Number(form.fees),
    }
    setSaving(true)
    setFormError(null)
    try {
      const saved = existing
        ? await updateConsultant(existing.id, draft)
        : await createConsultant(draft)
      onDone(saved)
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Failed to save the consultant',
      )
      setSaving(false)
    }
  }

  if (editId && !existing) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading consultant…' : 'Consultant not found.'}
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
          {existing ? 'Edit Consultant' : 'Add Consultant'}
        </h2>
        <p className="text-neutral-500 text-sm mb-6">
          Fields marked <span className="text-neutral-400">*</span> are required
        </p>

        <form onSubmit={handleSubmit}>
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <FormSelect
              label="Salutation"
              value={form.salutation}
              onChange={set('salutation')}
              options={salutationOptions}
            />
            <FormSelect
              label="Gender"
              value={form.gender}
              onChange={set('gender')}
              options={genderOptions}
            />
            <FormField
              label="First Name"
              value={form.firstName}
              onChange={set('firstName')}
              required
              placeholder="Vikram"
            />
            <FormField
              label="Last Name"
              value={form.lastName}
              onChange={set('lastName')}
              required
              placeholder="Singh"
            />
            <FormSelect
              label="Role"
              value={form.role}
              onChange={set('role')}
              options={roleOptions}
            />
            <FormField
              label="Fees (₹)"
              type="number"
              min={0}
              value={form.fees}
              onChange={set('fees')}
              required
              placeholder="1500"
            />
            <FormField
              label="Phone 1"
              type="tel"
              value={form.phone1}
              onChange={set('phone1')}
              required
              placeholder="+91 98765 10001"
            />
            <FormField
              label="Phone 2"
              type="tel"
              value={form.phone2}
              onChange={set('phone2')}
              placeholder="+91 98765 10002"
            />
            <FormField
              label="Email"
              type="email"
              value={form.email}
              onChange={set('email')}
              placeholder="name@optika.com"
            />
            <FormField
              label="Address"
              value={form.address}
              onChange={set('address')}
              multiline
              fullWidth
              placeholder="Street, city"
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
                  : 'Save Consultant'}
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
