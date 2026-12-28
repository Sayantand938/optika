import { create } from 'zustand'
import { apiPatch } from '../api/client'
import type { OrderBillingInput, OrderDetail, PaymentMethod } from '../types'
import { messageOf } from './orderUtils'
import { useOrderStore } from './useOrderStore'

// Wizard step 4: billing (discount, advance, payment method). The total
// is computed server-side from the item lines; the balance due is
// derived. Split from useOrderStore to keep files under 300 lines
// (Rule 3).

interface BillingState {
  discount: string // raw input
  advance: string // raw input
  paymentMethod: PaymentMethod | ''
  submitting: boolean
  error: string | null
  setDiscount: (value: string) => void
  setAdvance: (value: string) => void
  setPaymentMethod: (method: PaymentMethod | '') => void
  /** Prefills the form from an already-saved billing (re-entering step 4). */
  prefillFromOrder: (order: OrderDetail) => void
  submitBilling: () => Promise<boolean>
  reset: () => void
}

export const useOrderBillingStore = create<BillingState>((set, get) => ({
  discount: '',
  advance: '',
  paymentMethod: '',
  submitting: false,
  error: null,

  setDiscount: (value) => set({ discount: value, error: null }),
  setAdvance: (value) => set({ advance: value, error: null }),
  setPaymentMethod: (method) => set({ paymentMethod: method, error: null }),

  prefillFromOrder: (order) =>
    set({
      discount: order.discount ? String(order.discount) : '',
      advance: order.advance ? String(order.advance) : '',
      paymentMethod: order.paymentMethod ?? '',
      error: null,
    }),

  submitBilling: async () => {
    const order = useOrderStore.getState().order
    if (!order) {
      set({ error: 'No draft order — please complete the earlier steps' })
      return false
    }
    const { discount, advance, paymentMethod } = get()
    if (!paymentMethod) {
      set({ error: 'Please choose a payment method' })
      return false
    }
    const discountNum = discount.trim() === '' ? 0 : Number(discount)
    const advanceNum = advance.trim() === '' ? 0 : Number(advance)
    if (Number.isNaN(discountNum) || discountNum < 0) {
      set({ error: 'Discount must be a non-negative number' })
      return false
    }
    if (Number.isNaN(advanceNum) || advanceNum < 0) {
      set({ error: 'Advance must be a non-negative number' })
      return false
    }
    const payload: OrderBillingInput = {
      discount: discountNum,
      advance: advanceNum,
      paymentMethod,
    }
    set({ submitting: true, error: null })
    try {
      const updated = await apiPatch<OrderDetail>(
        `/orders/${order.id}/billing`,
        payload,
      )
      useOrderStore.getState().setOrder(updated)
      useOrderStore.getState().goToStep(5)
      set({ submitting: false })
      return true
    } catch (e) {
      set({
        submitting: false,
        error: messageOf(e, 'Failed to save the billing details'),
      })
      return false
    }
  },

  reset: () =>
    set({
      discount: '',
      advance: '',
      paymentMethod: '',
      submitting: false,
      error: null,
    }),
}))
