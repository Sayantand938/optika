import { create } from 'zustand'
import { apiDelete, apiGet, apiPost, apiPut } from '../api/client'
import type { Customer, CustomerDraftInput } from '../types'

interface CustomerStore {
  customers: Customer[]
  loading: boolean
  error: string | null
  loadCustomers: () => Promise<void>
  createCustomer: (draft: CustomerDraftInput) => Promise<Customer>
  updateCustomer: (id: string, draft: CustomerDraftInput) => Promise<Customer>
  deleteCustomer: (id: string) => Promise<void>
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

// Server-backed store (AGENTS.md Rule 8: Zustand for shared state).
// All customer data comes from /api/v1/customers — the mock data source
// is retired now that the server exposes full CRUD.
export const useCustomerStore = create<CustomerStore>((set) => ({
  customers: [],
  loading: false,
  error: null,

  loadCustomers: async () => {
    set({ loading: true, error: null })
    try {
      const customers = await apiGet<Customer[]>('/customers')
      set({ customers, loading: false })
    } catch (e) {
      set({ loading: false, error: messageOf(e, 'Failed to load customers') })
    }
  },

  createCustomer: async (draft) => {
    set({ error: null })
    try {
      const created = await apiPost<Customer>('/customers', draft)
      set((s) => ({ customers: [...s.customers, created] }))
      return created
    } catch (e) {
      set({ error: messageOf(e, 'Failed to create the customer') })
      throw e
    }
  },

  updateCustomer: async (id, draft) => {
    set({ error: null })
    try {
      const updated = await apiPut<Customer>(`/customers/${id}`, draft)
      set((s) => ({
        customers: s.customers.map((c) => (c.id === id ? updated : c)),
      }))
      return updated
    } catch (e) {
      set({ error: messageOf(e, 'Failed to update the customer') })
      throw e
    }
  },

  deleteCustomer: async (id) => {
    set({ error: null })
    try {
      await apiDelete(`/customers/${id}`)
      set((s) => ({ customers: s.customers.filter((c) => c.id !== id) }))
    } catch (e) {
      set({ error: messageOf(e, 'Failed to delete the customer') })
      throw e
    }
  },
}))
