import { useEffect } from 'react'
import { defaultLabels } from '../dropdowns'
import { useDropdownStore } from './useDropdownStore'

/** Effective labels for a dropdown key: the managed list once it has
 *  loaded, the catalog defaults until then (and if the load fails, so
 *  forms keep working pre-migration). Triggers the store load on
 *  first use. */
export function useDropdownLabels(key: string): string[] {
  const groups = useDropdownStore((s) => s.groups)
  const load = useDropdownStore((s) => s.load)

  useEffect(() => {
    void load()
  }, [load])

  const group = groups.find((g) => g.key === key)
  return group ? group.labels : defaultLabels(key)
}
