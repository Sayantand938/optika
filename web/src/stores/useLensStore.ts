import { create } from 'zustand'
import { apiDelete, apiGet, apiPost, apiPut } from '../api/client'
import type { Lens, LensDraftInput } from '../types'

interface LensStore {
  lenses: Lens[]
  loading: boolean
  error: string | null
  loadLenses: () => Promise<void>
  createLens: (draft: LensDraftInput) => Promise<Lens>
  updateLens: (id: string, draft: LensDraftInput) => Promise<Lens>
  deleteLens: (id: string) => Promise<void>
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

// Server-backed store (AGENTS.md Rule 8: Zustand for shared state).
// All lens data comes from /api/v1/lenses — the mock data source is
// retired now that the server exposes full CRUD. The description is
// derived by the engine and never sent in drafts.
export const useLensStore = create<LensStore>((set) => ({
  lenses: [],
  loading: false,
  error: null,

  loadLenses: async () => {
    set({ loading: true, error: null })
    try {
      const lenses = await apiGet<Lens[]>('/lenses')
      set({ lenses, loading: false })
    } catch (e) {
      set({ loading: false, error: messageOf(e, 'Failed to load lenses') })
    }
  },

  createLens: async (draft) => {
    set({ error: null })
    try {
      const created = await apiPost<Lens>('/lenses', draft)
      set((s) => ({ lenses: [...s.lenses, created] }))
      return created
    } catch (e) {
      set({ error: messageOf(e, 'Failed to create the lens') })
      throw e
    }
  },

  updateLens: async (id, draft) => {
    set({ error: null })
    try {
      const updated = await apiPut<Lens>(`/lenses/${id}`, draft)
      set((s) => ({
        lenses: s.lenses.map((l) => (l.id === id ? updated : l)),
      }))
      return updated
    } catch (e) {
      set({ error: messageOf(e, 'Failed to update the lens') })
      throw e
    }
  },

  deleteLens: async (id) => {
    set({ error: null })
    try {
      await apiDelete(`/lenses/${id}`)
      set((s) => ({ lenses: s.lenses.filter((l) => l.id !== id) }))
    } catch (e) {
      set({ error: messageOf(e, 'Failed to delete the lens') })
      throw e
    }
  },
}))
