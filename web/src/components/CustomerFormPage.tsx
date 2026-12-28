import { useEffect, useState, type FormEvent } from 'react'
import { FormField } from './FormField'
import { FormSelect } from './FormSelect'
import { useCustomerStore } from '../stores/useCustomerStore'
import { useDropdownLabels } from '../stores/useDropdownLabels'
import { primaryButtonSurface, secondaryButtonSurface } from '../theme/surfaces'
import {
  type AgeGroup,
  type Customer,
  type CustomerDraftInput,
  type Gender,
  type Salutation,
} from '../types'

interface CustomerFormPageProps {
  onDone: (saved?: Customer) => void
  editId?: string
  /** Prefill for the create-from-wizard flow (combobox search text). */
  initialFirstName?: string
}

const emptyForm = {
  salutation: 'Mr.',
  firstName: '',
  lastName: '',
  gender: 'Male',
  ageGroup: 'Adult',
  phone1: '',
  phone2: '',
  email: '',
  address: '',
}

type FormState = typeof emptyForm

function toFormState(c: Customer): FormState {
  return {
    salutation: c.salutation,
    firstName: c.firstName,
    lastName: c.lastName,
    gender: c.gender,
    ageGroup: c.ageGroup,
    phone1: c.phone1,
    phone2: c.phone2 ?? '',
    email: c.email ?? '',
    address: c.address ?? '',
  }
}

export function CustomerFormPage({
  onDone,
  editId,
  initialFirstName,
}: CustomerFormPageProps) {
  const customers = useCustomerStore((s) => s.customers)
  const loading = useCustomerStore((s) => s.loading)
  const loadCustomers = useCustomerStore((s) => s.loadCustomers)
  const createCustomer = useCustomerStore((s) => s.createCustomer)
  const updateCustomer = useCustomerStore((s) => s.updateCustomer)
  const existing = customers.find((c) => c.id === editId)

  const [form, setForm] = useState<FormState>(() =>
    existing
      ? toFormState(existing)
      : { ...emptyForm, firstName: initialFirstName ?? '' },
  )
  const [saving, setSaving] = useState(false)
  const [formError, setFormError] = useState<string | null>(null)

  const salutationOptions = useDropdownLabels('salutation')
  const genderOptions = useDropdownLabels('gender')
  const ageGroupOptions = useDropdownLabels('age_group')

  useEffect(() => {
    if (customers.length === 0) void loadCustomers()
  }, [customers.length, loadCustomers])

  const set = (field: keyof FormState) => (value: string) =>
    setForm((f) => ({ ...f, [field]: value }))

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()
    const draft: CustomerDraftInput = {
      salutation: form.salutation as Salutation,
      firstName: form.firstName.trim(),
      lastName: form.lastName.trim(),
      gender: form.gender as Gender,
      ageGroup: form.ageGroup as AgeGroup,
      phone1: form.phone1.trim(),
      phone2: form.phone2.trim() || undefined,
      email: form.email.trim() || undefined,
      address: form.address.trim() || undefined,
    }
    setSaving(true)
    setFormError(null)
    try {
      const saved = existing
        ? await updateCustomer(existing.id, draft)
        : await createCustomer(draft)
      onDone(saved)
    } catch (err) {
      setFormError(
        err instanceof Error ? err.message : 'Failed to save the customer',
      )
      setSaving(false)
    }
  }

  if (editId && !existing) {
    return (
      <div className="flex-1 min-w-0 h-full overflow-y-auto bg-navy-950 p-4 md:p-8">
        <p className="text-neutral-400 mb-4">
          {loading ? 'Loading customer…' : 'Customer not found.'}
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
          {existing ? 'Edit Customer' : 'Add Customer'}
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
              placeholder="Rajesh"
            />
            <FormField
              label="Last Name"
              value={form.lastName}
              onChange={set('lastName')}
              required
              placeholder="Kumar"
            />
            <FormSelect
              label="Age Group"
              value={form.ageGroup}
              onChange={set('ageGroup')}
              options={ageGroupOptions}
            />
            <FormField
              label="Phone 1"
              type="tel"
              value={form.phone1}
              onChange={set('phone1')}
              required
              placeholder="+91 98765 43210"
            />
            <FormField
              label="Phone 2"
              type="tel"
              value={form.phone2}
              onChange={set('phone2')}
              placeholder="+91 91234 56780"
            />
            <FormField
              label="Email"
              type="email"
              value={form.email}
              onChange={set('email')}
              placeholder="name@example.com"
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
                  : 'Save Customer'}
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
