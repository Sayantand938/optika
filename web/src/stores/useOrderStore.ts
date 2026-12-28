import { create } from 'zustand'
import { apiGet, apiPost } from '../api/client'
import type {
  Customer,
  OrderDetail,
  OrderDraftInput,
  OrderPriority,
} from '../types'
import { messageOf, todayStr } from './orderUtils'

// Wizard shell + step 1 (customer, date, priority, order ID) + the final
// confirm action. Step-specific state lives in the sibling stores
// (useOrderConsultationStore, useOrderItemsStore, useOrderBillingStore) —
// this file used to hold the whole wizard and hit the 300-line limit
// (AGENTS.md Rule 3). Step stores import this one (never the reverse).

interface OrderWizardState {
  currentStep: number
  /** The draft order detail; replaced after every successful mutation. */
  order: OrderDetail | null
  submitting: boolean
  error: string | null
  // step 1
  customerId: string
  orderDate: string // YYYY-MM-DD
  priority: OrderPriority
  notes: string
  orderPrefix: string
  orderSeq: string // raw input; '' = auto-assign on the server
  lastAutoSeq: string // last value auto-filled by loadNextSeq
  customers: Customer[]
  loadingCustomers: boolean
  loadCustomers: () => Promise<void>
  /** Select a customer and ensure they are in the local list (used when
   *  returning from the create-customer form mid-wizard). */
  prefillCustomer: (customer: Customer) => void
  setCustomerId: (id: string) => void
  setOrderDate: (date: string) => void
  setPriority: (priority: OrderPriority) => void
  setNotes: (notes: string) => void
  setOrderPrefix: (prefix: string) => void
  setOrderSeq: (seq: string) => void
  /** Fetch the next auto sequence number for the current prefix. */
  loadNextSeq: () => Promise<void>
  submitStepOne: () => Promise<boolean>
  /** Replaces the order detail after a step-store mutation. */
  setOrder: (order: OrderDetail) => void
  goToStep: (step: number) => void
  /** Step 5: confirm the draft (draft -> confirmed, permanent). */
  confirmOrder: () => Promise<boolean>
  /** Shell + step-1 reset; the page also resets the step stores. */
  reset: () => void
}

export const useOrderStore = create<OrderWizardState>((set, get) => ({
  currentStep: 1,
  order: null,
  submitting: false,
  error: null,
  customerId: '',
  orderDate: todayStr(),
  priority: 'normal',
  notes: '',
  orderPrefix: 'ABC',
  orderSeq: '',
  lastAutoSeq: '',
  customers: [],
  loadingCustomers: false,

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
  setPriority: (priority) => set({ priority, error: null }),
  setNotes: (notes) => set({ notes }),
  setOrderPrefix: (prefix) =>
    set((s) => {
      // If the seq field still shows an auto-filled value, it belongs to
      // the OLD prefix — clear it so the blur fetch refills for the new
      // one. A manually typed seq (differs from lastAutoSeq) is kept.
      const wasAuto = s.orderSeq !== '' && s.orderSeq === s.lastAutoSeq
      return {
        orderPrefix: prefix,
        error: null,
        ...(wasAuto ? { orderSeq: '', lastAutoSeq: '' } : {}),
      }
    }),
  setOrderSeq: (seq) => set({ orderSeq: seq, error: null }),

  loadNextSeq: async () => {
    const prefix = get().orderPrefix.trim() || 'ABC'
    try {
      const res = await apiGet<{ prefix: string; nextSeq: number }>(
        `/orders/next-seq?prefix=${encodeURIComponent(prefix)}`,
      )
      // Discard stale responses: a fetch started for an earlier prefix
      // (mount, previous blur) can resolve after the user has moved on.
      // Without this check the old prefix's seq clobbers the new one —
      // the lastAutoSeq guard alone cannot see request ordering.
      const currentPrefix = get().orderPrefix.trim() || 'ABC'
      if (currentPrefix !== prefix) return
      const next = String(res.nextSeq)
      const current = get().orderSeq.trim()
      // Never clobber a manually edited number: only auto-fill when the
      // field is empty or still shows the previous auto value.
      if (current === '' || current === get().lastAutoSeq) {
        set({ orderSeq: next, lastAutoSeq: next })
      }
    } catch {
      // Keep the current seq — submit surfaces any server error.
    }
  },

  submitStepOne: async () => {
    const { customerId, orderDate, priority, notes, orderPrefix, orderSeq } =
      get()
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
        priority,
        orderPrefix: prefix,
        ...(seq ? { orderSeq: Number(seq) } : {}),
        notes: notes.trim() || undefined,
      }
      const order = await apiPost<OrderDetail>('/orders', draft)
      set({ order, submitting: false, currentStep: 2 })
      return true
    } catch (e) {
      set({
        submitting: false,
        error: messageOf(e, 'Failed to create the order'),
      })
      return false
    }
  },

  setOrder: (order) => set({ order, error: null }),
  goToStep: (step) => set({ currentStep: step, error: null }),

  confirmOrder: async () => {
    const order = get().order
    if (!order) {
      set({ error: 'No draft order — please complete the earlier steps' })
      return false
    }
    set({ submitting: true, error: null })
    try {
      const confirmed = await apiPost<OrderDetail>(
        `/orders/${order.id}/confirm`,
        {},
      )
      set({ order: confirmed, submitting: false })
      return true
    } catch (e) {
      set({
        submitting: false,
        error: messageOf(e, 'Failed to confirm the order'),
      })
      return false
    }
  },

  reset: () =>
    set({
      currentStep: 1,
      order: null,
      submitting: false,
      error: null,
      customerId: '',
      orderDate: todayStr(),
      priority: 'normal',
      notes: '',
      orderPrefix: 'ABC',
      orderSeq: '',
      lastAutoSeq: '',
    }),
}))
