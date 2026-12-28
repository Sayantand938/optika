import { create } from 'zustand'
import { apiGet, apiPatch } from '../api/client'
import type {
  Consultant,
  OrderDetail,
  OrderDetailsInput,
  Prescription,
} from '../types'
import { emptyPrescription, messageOf, todayStr } from './orderUtils'
import type { PrescriptionField } from './orderUtils'
import { useOrderStore } from './useOrderStore'

// Wizard step 2: consultation (consultant + date) or walk-in (skips both),
// plus the prescription — owned by this order, never reused.
// Split from useOrderStore to keep files under 300 lines (Rule 3).

interface ConsultationState {
  walkIn: boolean
  consultantId: string
  consultationDate: string // YYYY-MM-DD
  prescription: Record<PrescriptionField, string> // raw form strings
  consultants: Consultant[]
  loadingConsultants: boolean
  submitting: boolean
  error: string | null
  loadConsultants: () => Promise<void>
  setWalkIn: (walkIn: boolean) => void
  setConsultantId: (id: string) => void
  setConsultationDate: (date: string) => void
  setPrescriptionField: (field: PrescriptionField, value: string) => void
  submitStepTwo: () => Promise<boolean>
  reset: () => void
}

export const useOrderConsultationStore = create<ConsultationState>(
  (set, get) => ({
    walkIn: false,
    consultantId: '',
    consultationDate: todayStr(),
    prescription: emptyPrescription(),
    consultants: [],
    loadingConsultants: false,
    submitting: false,
    error: null,

    loadConsultants: async () => {
      set({ loadingConsultants: true, error: null })
      try {
        const consultants = await apiGet<Consultant[]>('/consultants')
        set({ consultants, loadingConsultants: false })
      } catch (e) {
        set({
          loadingConsultants: false,
          error: messageOf(e, 'Failed to load consultants'),
        })
      }
    },

    setWalkIn: (walkIn) =>
      set({
        walkIn,
        // walk-in skips consultant + consultation date entirely
        consultantId: walkIn ? '' : get().consultantId,
        consultationDate: walkIn ? '' : get().consultationDate,
        error: null,
      }),
    setConsultantId: (id) => set({ consultantId: id, error: null }),
    setConsultationDate: (date) => set({ consultationDate: date, error: null }),
    setPrescriptionField: (field, value) =>
      set((s) => ({
        prescription: { ...s.prescription, [field]: value },
        error: null,
      })),

    submitStepTwo: async () => {
      const shell = useOrderStore.getState()
      const order = shell.order
      if (!order) {
        set({ error: 'No draft order — please complete step 1 first' })
        return false
      }
      const { walkIn, consultantId, consultationDate, prescription } = get()
      if (!walkIn && !consultantId) {
        set({ error: 'Please choose a consultant (or switch to walk-in)' })
        return false
      }
      if (!walkIn && !consultationDate) {
        set({ error: 'Please choose a consultation date' })
        return false
      }
      const fields = Object.entries(prescription) as [
        PrescriptionField,
        string,
      ][]
      if (fields.some(([, v]) => v.trim() === '')) {
        set({ error: 'Please fill in every prescription field' })
        return false
      }
      const numbers = Object.fromEntries(
        fields.map(([k, v]) => [k, Number(v)]),
      ) as unknown as Prescription
      if (Object.values(numbers).some((n) => Number.isNaN(n))) {
        set({ error: 'Prescription fields must be numbers' })
        return false
      }
      const payload: OrderDetailsInput = {
        walkIn,
        consultantId: walkIn ? undefined : consultantId,
        consultationDate: walkIn ? undefined : consultationDate,
        prescription: numbers,
      }
      set({ submitting: true, error: null })
      try {
        const updated = await apiPatch<OrderDetail>(
          `/orders/${order.id}`,
          payload,
        )
        useOrderStore.getState().setOrder(updated)
        useOrderStore.getState().goToStep(3)
        set({ submitting: false })
        return true
      } catch (e) {
        set({
          submitting: false,
          error: messageOf(e, 'Failed to save the consultation details'),
        })
        return false
      }
    },

    reset: () =>
      set({
        walkIn: false,
        consultantId: '',
        consultationDate: todayStr(),
        prescription: emptyPrescription(),
        submitting: false,
        error: null,
      }),
  }),
)
