import { create } from 'zustand'
import { apiGet, apiPatch, apiPost } from '../api/client'
import type {
  Consultant,
  Customer,
  Order,
  OrderDetailsInput,
  OrderDraftInput,
  Prescription,
} from '../types'

// Wizard state for the order flow (AGENTS.md Rule 8: Zustand for shared
// state). Steps are additive: later wizard steps add fields + actions here
// without restructuring the shell.

type PrescriptionField = keyof Prescription

interface OrderWizardState {
  currentStep: number
  // step 1
  customerId: string
  orderDate: string // YYYY-MM-DD
  notes: string
  orderPrefix: string
  orderSeq: string // raw input; '' = auto-assign on the server
  lastAutoSeq: string // last value auto-filled by loadNextSeq
  customers: Customer[]
  loadingCustomers: boolean
  // step 2
  walkIn: boolean
  consultantId: string
  consultationDate: string // YYYY-MM-DD
  prescription: Record<PrescriptionField, string> // raw form strings
  consultants: Consultant[]
  loadingConsultants: boolean
  // shared async state
  submitting: boolean
  error: string | null
  createdOrder: Order | null // draft from step 1
  savedOrder: Order | null // after step 2 PATCH
  loadCustomers: () => Promise<void>
  loadConsultants: () => Promise<void>
  setCustomerId: (id: string) => void
  /** Select a customer and ensure they are in the local list (used when
   *  returning from the create-customer form mid-wizard). */
  prefillCustomer: (customer: Customer) => void
  setOrderDate: (date: string) => void
  setNotes: (notes: string) => void
  setOrderPrefix: (prefix: string) => void
  setOrderSeq: (seq: string) => void
  /** Fetch the next auto sequence number for the current prefix. */
  loadNextSeq: () => Promise<void>
  setWalkIn: (walkIn: boolean) => void
  setConsultantId: (id: string) => void
  setConsultationDate: (date: string) => void
  setPrescriptionField: (field: PrescriptionField, value: string) => void
  submitStepOne: () => Promise<boolean>
  submitStepTwo: () => Promise<boolean>
  reset: () => void
}

function todayStr(): string {
  const d = new Date()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${m}-${day}`
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

const emptyPrescription = (): Record<PrescriptionField, string> => ({
  odSph: '',
  odCyl: '',
  odAxis: '',
  osSph: '',
  osCyl: '',
  osAxis: '',
  pd: '',
})

export const useOrderStore = create<OrderWizardState>((set, get) => ({
  currentStep: 1,
  customerId: '',
  orderDate: todayStr(),
  notes: '',
  orderPrefix: 'ABC',
  orderSeq: '',
  lastAutoSeq: '',
  customers: [],
  loadingCustomers: false,
  walkIn: false,
  consultantId: '',
  consultationDate: todayStr(),
  prescription: emptyPrescription(),
  consultants: [],
  loadingConsultants: false,
  submitting: false,
  error: null,
  createdOrder: null,
  savedOrder: null,

  loadCustomers: async () => {
    set({ loadingCustomers: true, error: null })
    try {
      const customers = await apiGet<Customer[]>('/customers')
      set({ customers, loadingCustomers: false })
    } catch (e) {
      set({
        loadingCustomers: false,
        error: messageOf(e, 'Failed to load customers'),
      })
    }
  },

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

  setCustomerId: (id) => set({ customerId: id, error: null }),
  prefillCustomer: (customer) =>
    set((s) => ({
      customerId: customer.id,
      customers: s.customers.some((c) => c.id === customer.id)
        ? s.customers
        : [...s.customers, customer],
      error: null,
    })),
  setOrderDate: (date) => set({ orderDate: date, error: null }),
  setNotes: (notes) => set({ notes }),
  setOrderPrefix: (prefix) => set({ orderPrefix: prefix, error: null }),
  setOrderSeq: (seq) => set({ orderSeq: seq, error: null }),

  loadNextSeq: async () => {
    const prefix = get().orderPrefix.trim() || 'ABC'
    try {
      const res = await apiGet<{ prefix: string; nextSeq: number }>(
        `/orders/next-seq?prefix=${encodeURIComponent(prefix)}`,
      )
      const next = String(res.nextSeq)
      const current = get().orderSeq.trim()
      // Never clobber a manually edited number: only auto-fill when the
      // field is empty or still shows the previous auto value. (A fetch
      // started on prefix blur can resolve after the user typed a seq.)
      if (current === '' || current === get().lastAutoSeq) {
        set({ orderSeq: next, lastAutoSeq: next })
      }
    } catch {
      // Keep the current seq — submit surfaces any server error.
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

  submitStepOne: async () => {
    const { customerId, orderDate, notes, orderPrefix, orderSeq } = get()
    if (!customerId) {
      set({ error: 'Please choose a customer' })
      return false
    }
    if (!orderDate) {
      set({ error: 'Please choose an order date' })
      return false
    }
    const prefix = orderPrefix.trim()
    if (!prefix) {
      set({ error: 'Order ID prefix is required (e.g. ABC)' })
      return false
    }
    const seq = orderSeq.trim()
    if (seq && (!/^\d+$/.test(seq) || Number(seq) < 1)) {
      set({
        error:
          'Order ID number must be a positive whole number — or leave it empty for auto',
      })
      return false
    }
    set({ submitting: true, error: null })
    try {
      const draft: OrderDraftInput = {
        customerId,
        orderDate,
        orderPrefix: prefix,
        ...(seq ? { orderSeq: Number(seq) } : {}),
        notes: notes.trim() || undefined,
      }
      const order = await apiPost<Order>('/orders', draft)
      set({ createdOrder: order, submitting: false, currentStep: 2 })
      return true
    } catch (e) {
      set({
        submitting: false,
        error: messageOf(e, 'Failed to create the order'),
      })
      return false
    }
  },

  submitStepTwo: async () => {
    const { createdOrder, walkIn, consultantId, consultationDate, prescription } =
      get()
    if (!createdOrder) {
      set({ error: 'No draft order — please complete step 1 first' })
      return false
    }
    if (!walkIn && !consultantId) {
      set({ error: 'Please choose a consultant (or switch to walk-in)' })
      return false
    }
    if (!walkIn && !consultationDate) {
      set({ error: 'Please choose a consultation date' })
      return false
    }
    const fields = Object.entries(prescription) as [PrescriptionField, string][]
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
      const order = await apiPatch<Order>(
        `/orders/${createdOrder.id}`,
        payload,
      )
      set({ savedOrder: order, submitting: false })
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
      currentStep: 1,
      customerId: '',
      orderDate: todayStr(),
      notes: '',
      orderPrefix: 'ABC',
      orderSeq: '',
      lastAutoSeq: '',
      walkIn: false,
      consultantId: '',
      consultationDate: todayStr(),
      prescription: emptyPrescription(),
      error: null,
      createdOrder: null,
      savedOrder: null,
    }),
}))
