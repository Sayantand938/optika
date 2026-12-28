import type { Frame, Lens } from '../types'

// Faceted filtering for the wizard step-3 product pickers (spec v6,
// docs/features/order_wizard.md). Pure functions over the already-loaded
// catalogue lists — no server round-trips. Each dropdown field of the
// product forms is a filter; dropdown options cascade (only values still
// possible given the other active filters are suggested).

/** One filterable dropdown field of a product. */
export interface FilterField<T> {
  key: string
  label: string
  get: (product: T) => string
}

/** Active filter values by field key; '' (or absent) = unset. */
export type ActiveFilters = Record<string, string>

export const FRAME_FILTER_FIELDS: FilterField<Frame>[] = [
  { key: 'frameCategory', label: 'Category', get: (f) => f.frameCategory },
  { key: 'gender', label: 'Gender', get: (f) => f.gender },
  { key: 'frameMaterial', label: 'Material', get: (f) => f.frameMaterial },
  { key: 'frameShape', label: 'Shape', get: (f) => f.frameShape },
  { key: 'frameColor', label: 'Color', get: (f) => f.frameColor },
  { key: 'warranty', label: 'Warranty', get: (f) => f.warranty },
]

export const LENS_FILTER_FIELDS: FilterField<Lens>[] = [
  { key: 'lensType', label: 'Type', get: (l) => l.lensType },
  { key: 'lensMaterial', label: 'Material', get: (l) => l.lensMaterial },
  { key: 'lensCoating', label: 'Coating', get: (l) => l.lensCoating },
  { key: 'lensIndex', label: 'Index', get: (l) => String(l.lensIndex) },
]

function isSet(value: string | undefined): value is string {
  return value !== undefined && value !== ''
}

/** Products matching every active filter (unset filters ignored). */
export function applyFilters<T>(
  products: T[],
  fields: FilterField<T>[],
  filters: ActiveFilters,
): T[] {
  const active = fields.filter((f) => isSet(filters[f.key]))
  if (active.length === 0) return products
  return products.filter((p) =>
    active.every((f) => f.get(p) === filters[f.key]),
  )
}

/** Distinct values for one field among the products matching all OTHER
 *  active filters — the cascading suggestion list for that dropdown.
 *  The field's own current value is always included so a selection never
 *  disappears from its own dropdown. */
export function availableOptions<T>(
  products: T[],
  fields: FilterField<T>[],
  filters: ActiveFilters,
  fieldKey: string,
): string[] {
  const field = fields.find((f) => f.key === fieldKey)
  if (!field) return []
  const others = fields.filter((f) => f.key !== fieldKey)
  const pool = applyFilters(products, others, filters)
  const values = new Set(pool.map((p) => field.get(p)))
  if (isSet(filters[fieldKey])) values.add(filters[fieldKey])
  return [...values].sort(compareOptions)
}

/** Numeric-aware sort: lens indices (1.5, 1.56, 1.67) order numerically,
 *  everything else alphabetically. */
function compareOptions(a: string, b: string): number {
  const na = Number(a)
  const nb = Number(b)
  if (!Number.isNaN(na) && !Number.isNaN(nb) && a.trim() !== '' && b.trim() !== '') {
    return na - nb
  }
  return a.localeCompare(b)
}

/** Filter values prefilled from a chosen product — used when the user
 *  clicks a product in the narrowed list: its values agree with the
 *  active filters, so this only fills the previously-unset fields. */
export function filtersFromProduct<T>(
  fields: FilterField<T>[],
  product: T,
): ActiveFilters {
  const filters: ActiveFilters = {}
  for (const f of fields) filters[f.key] = f.get(product)
  return filters
}
