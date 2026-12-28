import { create } from 'zustand'
import { apiDelete, apiGet, apiPost, apiPut } from '../api/client'
import type { Frame, FrameDraftInput } from '../types'

interface FrameStore {
  frames: Frame[]
  loading: boolean
  error: string | null
  loadFrames: () => Promise<void>
  createFrame: (draft: FrameDraftInput) => Promise<Frame>
  updateFrame: (id: string, draft: FrameDraftInput) => Promise<Frame>
  deleteFrame: (id: string) => Promise<void>
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

// Server-backed store (AGENTS.md Rule 8: Zustand for shared state).
// All frame data comes from /api/v1/frames — the mock data source is
// retired now that the server exposes full CRUD. The description is
// derived by the engine and never sent in drafts.
export const useFrameStore = create<FrameStore>((set) => ({
  frames: [],
  loading: false,
  error: null,

  loadFrames: async () => {
    set({ loading: true, error: null })
    try {
      const frames = await apiGet<Frame[]>('/frames')
      set({ frames, loading: false })
    } catch (e) {
      set({ loading: false, error: messageOf(e, 'Failed to load frames') })
    }
  },

  createFrame: async (draft) => {
    set({ error: null })
    try {
      const created = await apiPost<Frame>('/frames', draft)
      set((s) => ({ frames: [...s.frames, created] }))
      return created
    } catch (e) {
      set({ error: messageOf(e, 'Failed to create the frame') })
      throw e
    }
  },

  updateFrame: async (id, draft) => {
    set({ error: null })
    try {
      const updated = await apiPut<Frame>(`/frames/${id}`, draft)
      set((s) => ({
        frames: s.frames.map((f) => (f.id === id ? updated : f)),
      }))
      return updated
    } catch (e) {
      set({ error: messageOf(e, 'Failed to update the frame') })
      throw e
    }
  },

  deleteFrame: async (id) => {
    set({ error: null })
    try {
      await apiDelete(`/frames/${id}`)
      set((s) => ({ frames: s.frames.filter((f) => f.id !== id) }))
    } catch (e) {
      set({ error: messageOf(e, 'Failed to delete the frame') })
      throw e
    }
  },
}))
