import { useEffect, type FormEvent } from 'react'
import { FormField } from './FormField'
import { PrescriptionInput } from './PrescriptionInput'
import { WizardCard } from './WizardCard'
import { WizardActions } from './WizardActions'
import { useOrderConsultationStore } from '../stores/useOrderConsultationStore'
import { useOrderStore } from '../stores/useOrderStore'
import { inputFieldSurface, primaryButtonSurface } from '../theme/surfaces'
import { todayStr } from '../stores/orderUtils'

const selectClass = `w-full ${inputFieldSurface} px-3 py-2.5 text-white`

// Wizard step 2: consultation (consultant + date) or walk-in (skips both),
// plus the prescription — owned by this order, never reused.
export function OrderStepConsultation() {
  const consultants = useOrderConsultationStore((s) => s.consultants)
  const loadingConsultants = useOrderConsultationStore(
    (s) => s.loadingConsultants,
  )
  const walkIn = useOrderConsultationStore((s) => s.walkIn)
  const consultantId = useOrderConsultationStore((s) => s.consultantId)
  const consultationDate = useOrderConsultationStore(
    (s) => s.consultationDate,
  )
  const prescription = useOrderConsultationStore((s) => s.prescription)
  const submitting = useOrderConsultationStore((s) => s.submitting)
  const error = useOrderConsultationStore((s) => s.error)
  const order = useOrderStore((s) => s.order)
  const loadConsultants = useOrderConsultationStore((s) => s.loadConsultants)
  const setWalkIn = useOrderConsultationStore((s) => s.setWalkIn)
  const setConsultantId = useOrderConsultationStore((s) => s.setConsultantId)
  const setConsultationDate = useOrderConsultationStore(
    (s) => s.setConsultationDate,
  )
  const setPrescriptionField = useOrderConsultationStore(
    (s) => s.setPrescriptionField,
  )
  const submitStepTwo = useOrderConsultationStore((s) => s.submitStepTwo)

  useEffect(() => {
    void loadConsultants()
  }, [loadConsultants])

  function handleSubmit(e: FormEvent) {
    e.preventDefault()
    void submitStepTwo()
  }

  return (
    <WizardCard
      title="Consultation & prescription"
      description="Who saw the customer and the prescription for this order — every order gets its own."
    >
      <form onSubmit={handleSubmit}>
        {order && (
          <p className="text-xs text-neutral-500 mb-4 font-mono">
            Draft order {order.orderNumber} — saved in step 1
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

        <WizardActions
          error={error}
          hint="Updates the draft with the consultation & prescription."
        >
          <button
            type="submit"
            disabled={submitting}
            className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
          >
            {submitting ? 'Saving…' : 'Next →'}
          </button>
        </WizardActions>
      </form>
    </WizardCard>
  )
}
