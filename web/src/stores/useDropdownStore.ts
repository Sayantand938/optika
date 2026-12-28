import { create } from 'zustand'
import { apiDelete, apiGet, apiPatch, apiPost } from '../api/client'
import type { DropdownGroup } from '../dropdowns'

interface DropdownStore {
  groups: DropdownGroup[]
  loaded: boolean
  loading: boolean
  error: string | null
  load: () => Promise<void>
  addOption: (key: string, label: string) => Promise<void>
  renameOption: (
    key: string,
    oldLabel: string,
    newLabel: string,
  ) => Promise<number>
  deleteOption: (key: string, label: string) => Promise<void>
  fetchUsage: (key: string, label: string) => Promise<Record<string, number>>
}

function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

// Server-backed store for the managed dropdown option lists
// (docs/features/dropdown_management.md). Forms read the effective
// labels through useDropdownLabels, which falls back to the catalog
// defaults until the managed lists have loaded.
export const useDropdownStore = create<DropdownStore>((set, get) => ({
  groups: [],
  loaded: false,
  loading: false,
  error: null,

  load: async () => {
    if (get().loaded || get().loading) return
    set({ loading: true, error: null })
    try {
      const groups = await apiGet<DropdownGroup[]>('/dropdown-options')
      set({ groups, loaded: true, loading: false })
    } catch (e) {
      // Not fatal: forms keep working on the default lists.
      set({
        loading: false,
        error: messageOf(e, 'Failed to load dropdown options'),
      })
    }
  },

  addOption: async (key, label) => {
    await apiPost('/dropdown-options', { key, label })
    set({ loaded: false })
    await get().load()
  },

  renameOption: async (key, oldLabel, newLabel) => {
    const res = await apiPatch<{ updated: number }>(
      `/dropdown-options/${encodeURIComponent(key)}`,
      { oldLabel, newLabel },
    )
    set({ loaded: false })
    await get().load()
    return res.updated
  },

  deleteOption: async (key, label) => {
    await apiDelete(
      `/dropdown-options/${encodeURIComponent(key)}?label=${encodeURIComponent(label)}`,
    )
    set({ loaded: false })
    await get().load()
  },

  fetchUsage: (key, label) =>
    apiGet<Record<string, number>>(
      `/dropdown-options/${encodeURIComponent(key)}/usage?label=${encodeURIComponent(label)}`,
    ),
}))
