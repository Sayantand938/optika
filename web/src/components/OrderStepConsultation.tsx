import { useEffect, type FormEvent } from 'react'
import { FormField } from './FormField'
import { PrescriptionInput } from './PrescriptionInput'
import { useOrderStore } from '../stores/useOrderStore'
import { inputFieldSurface, primaryButtonSurface } from '../theme/surfaces'

const selectClass = `w-full ${inputFieldSurface} px-3 py-2.5 text-white`

function todayStr(): string {
  const d = new Date()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${m}-${day}`
}

// Wizard step 2: consultation (consultant + date) or walk-in (skips both),
// plus the prescription — owned by this order, never reused.
export function OrderStepConsultation() {
  const consultants = useOrderStore((s) => s.consultants)
  const loadingConsultants = useOrderStore((s) => s.loadingConsultants)
  const walkIn = useOrderStore((s) => s.walkIn)
  const consultantId = useOrderStore((s) => s.consultantId)
  const consultationDate = useOrderStore((s) => s.consultationDate)
  const prescription = useOrderStore((s) => s.prescription)
  const submitting = useOrderStore((s) => s.submitting)
  const error = useOrderStore((s) => s.error)
  const createdOrder = useOrderStore((s) => s.createdOrder)
  const loadConsultants = useOrderStore((s) => s.loadConsultants)
  const setWalkIn = useOrderStore((s) => s.setWalkIn)
  const setConsultantId = useOrderStore((s) => s.setConsultantId)
  const setConsultationDate = useOrderStore((s) => s.setConsultationDate)
  const setPrescriptionField = useOrderStore((s) => s.setPrescriptionField)
  const submitStepTwo = useOrderStore((s) => s.submitStepTwo)

  useEffect(() => {
    void loadConsultants()
  }, [loadConsultants])

  function handleSubmit(e: FormEvent) {
    e.preventDefault()
    void submitStepTwo()
  }

  return (
    <form onSubmit={handleSubmit}>
      {createdOrder && (
        <p className="text-xs text-neutral-500 mb-4 font-mono">
          Draft order {createdOrder.id.slice(0, 8)} — saved in step 1
        </p>
      )}

      <label className="flex items-center gap-3 mb-5 cursor-pointer select-none">
        <input
          type="checkbox"
          checked={walkIn}
          onChange={(e) => setWalkIn(e.target.checked)}
          className="w-4 h-4 accent-neutral-100"
        />
        <span className="text-sm text-neutral-300">
          Walk-in — skip consultant &amp; consultation date
        </span>
      </label>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        {!walkIn && (
          <>
            <label className="flex flex-col gap-1.5">
              <span className="text-sm text-neutral-400">
                Consultant <span className="text-neutral-400">*</span>
              </span>
              <select
                value={consultantId}
                onChange={(e) => setConsultantId(e.target.value)}
                required
                disabled={loadingConsultants}
                className={selectClass}
              >
                <option value="" disabled>
                  {loadingConsultants
                    ? 'Loading consultants…'
                    : 'Choose a consultant'}
                </option>
                {consultants.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.salutation} {c.firstName} {c.lastName} — {c.role}
                  </option>
                ))}
              </select>
            </label>
            <FormField
              label="Consultation Date"
              type="date"
              value={consultationDate}
              onChange={setConsultationDate}
              required
              max={todayStr()}
            />
          </>
        )}

        <PrescriptionInput
          values={prescription}
          onChange={setPrescriptionField}
        />
      </div>

      {error && <p className="mt-4 text-sm text-red-400">{error}</p>}

      <div className="mt-6 flex items-center gap-3">
        <button
          type="submit"
          disabled={submitting}
          className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
        >
          {submitting ? 'Saving…' : 'Next →'}
        </button>
        <span className="text-xs text-neutral-500">
          Updates the draft order with the consultation &amp; prescription.
        </span>
      </div>
    </form>
  )
}
