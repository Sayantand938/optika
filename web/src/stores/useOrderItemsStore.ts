import { create } from 'zustand'
import { apiDelete, apiPatch, apiPost } from '../api/client'
import type { OrderDetail, OrderItemInput } from '../types'
import { messageOf } from './orderUtils'
import { useOrderStore } from './useOrderStore'

// Wizard step 3: order item lines (frames/lenses with quantities).
// Lines persist immediately as they are added/changed — Next just
// advances. The add-form selection state is component-local (Rule 8).
// Split from useOrderStore to keep files under 300 lines (Rule 3).

interface ItemsState {
  submitting: boolean
  error: string | null
  addItem: (input: OrderItemInput) => Promise<boolean>
  setQuantity: (itemId: string, quantity: number) => Promise<boolean>
  removeItem: (itemId: string) => Promise<boolean>
  reset: () => void
}

export const useOrderItemsStore = create<ItemsState>((set) => ({
  submitting: false,
  error: null,

  addItem: async (input) => {
    const order = useOrderStore.getState().order
    if (!order) {
      set({ error: 'No draft order — please complete the earlier steps' })
      return false
    }
    set({ submitting: true, error: null })
    try {
      const updated = await apiPost<OrderDetail>(
        `/orders/${order.id}/items`,
        input,
      )
      useOrderStore.getState().setOrder(updated)
      set({ submitting: false })
      return true
    } catch (e) {
      set({ submitting: false, error: messageOf(e, 'Failed to add the item') })
      return false
    }
  },

  setQuantity: async (itemId, quantity) => {
    const order = useOrderStore.getState().order
    if (!order) {
      set({ error: 'No draft order — please complete the earlier steps' })
      return false
    }
    set({ submitting: true, error: null })
    try {
      const updated = await apiPatch<OrderDetail>(
        `/orders/${order.id}/items/${itemId}`,
        { quantity },
      )
      useOrderStore.getState().setOrder(updated)
      set({ submitting: false })
      return true
    } catch (e) {
      set({
        submitting: false,
        error: messageOf(e, 'Failed to update the quantity'),
      })
      return false
    }
  },

  removeItem: async (itemId) => {
    const order = useOrderStore.getState().order
    if (!order) {
      set({ error: 'No draft order — please complete the earlier steps' })
      return false
    }
    set({ submitting: true, error: null })
    try {
      const updated = await apiDelete<OrderDetail>(
        `/orders/${order.id}/items/${itemId}`,
      )
      useOrderStore.getState().setOrder(updated)
      set({ submitting: false })
      return true
    } catch (e) {
      set({
        submitting: false,
        error: messageOf(e, 'Failed to remove the item'),
      })
      return false
    }
  },

  reset: () => set({ submitting: false, error: null }),
}))
