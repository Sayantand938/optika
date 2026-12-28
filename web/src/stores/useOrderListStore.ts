import { create } from 'zustand'
import { apiDelete, apiGet } from '../api/client'
import type { Order } from '../types'

interface OrderListStore {
  orders: Order[]
  loading: boolean
  error: string | null
  loadOrders: () => Promise<void>
  deleteOrder: (id: string) => Promise<void>
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

// Order list state, separate from the wizard store (useOrderStore) which
// is near the 300-line file limit (AGENTS.md Rule 3).
export const useOrderListStore = create<OrderListStore>((set) => ({
  orders: [],
  loading: false,
  error: null,

  loadOrders: async () => {
    set({ loading: true, error: null })
    try {
      const orders = await apiGet<Order[]>('/orders')
      set({ orders, loading: false })
    } catch (e) {
      set({ loading: false, error: messageOf(e, 'Failed to load orders') })
    }
  },

  deleteOrder: async (id) => {
    set({ error: null })
    try {
      await apiDelete(`/orders/${id}`)
      set((s) => ({ orders: s.orders.filter((o) => o.id !== id) }))
    } catch (e) {
      set({ error: messageOf(e, 'Failed to delete the order') })
      throw e
    }
  },
}))
