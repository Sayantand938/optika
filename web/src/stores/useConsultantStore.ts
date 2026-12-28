import { create } from 'zustand'
import { apiDelete, apiGet, apiPost, apiPut } from '../api/client'
import type { Consultant, ConsultantDraftInput } from '../types'

interface ConsultantStore {
  consultants: Consultant[]
  loading: boolean
  error: string | null
  loadConsultants: () => Promise<void>
  createConsultant: (draft: ConsultantDraftInput) => Promise<Consultant>
  updateConsultant: (id: string, draft: ConsultantDraftInput) => Promise<Consultant>
  deleteConsultant: (id: string) => Promise<void>
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

// Server-backed store (AGENTS.md Rule 8: Zustand for shared state).
// All consultant data comes from /api/v1/consultants — the mock data
// source is retired now that the server exposes full CRUD.
export const useConsultantStore = create<ConsultantStore>((set) => ({
  consultants: [],
  loading: false,
  error: null,

  loadConsultants: async () => {
    set({ loading: true, error: null })
    try {
      const consultants = await apiGet<Consultant[]>('/consultants')
      set({ consultants, loading: false })
    } catch (e) {
      set({ loading: false, error: messageOf(e, 'Failed to load consultants') })
    }
  },

  createConsultant: async (draft) => {
    set({ error: null })
    try {
      const created = await apiPost<Consultant>('/consultants', draft)
      set((s) => ({ consultants: [...s.consultants, created] }))
      return created
    } catch (e) {
      set({ error: messageOf(e, 'Failed to create the consultant') })
      throw e
    }
  },

  updateConsultant: async (id, draft) => {
    set({ error: null })
    try {
      const updated = await apiPut<Consultant>(`/consultants/${id}`, draft)
      set((s) => ({
        consultants: s.consultants.map((c) => (c.id === id ? updated : c)),
      }))
      return updated
    } catch (e) {
      set({ error: messageOf(e, 'Failed to update the consultant') })
      throw e
    }
  },

  deleteConsultant: async (id) => {
    set({ error: null })
    try {
      await apiDelete(`/consultants/${id}`)
      set((s) => ({ consultants: s.consultants.filter((c) => c.id !== id) }))
    } catch (e) {
      set({ error: messageOf(e, 'Failed to delete the consultant') })
      throw e
    }
  },
}))
