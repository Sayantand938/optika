import { inputFieldSurface } from '../theme/surfaces'
import {
  availableOptions,
  type ActiveFilters,
  type FilterField,
} from '../utils/productFilters'

interface ProductFilterBarProps<T> {
  products: T[]
  fields: FilterField<T>[]
  filters: ActiveFilters
  onChange: (key: string, value: string) => void
  onClear: () => void
}

// Faceted filter dropdowns for the step-3 product picker (spec v6).
// Each dropdown only suggests values still possible given the OTHER
// active filters (cascading), so the list narrows as filters are chosen
// and no dead-end combination can be picked.
export function ProductFilterBar<T>({
  products,
  fields,
  filters,
  onChange,
  onClear,
}: ProductFilterBarProps<T>) {
  const hasActive = fields.some((f) => filters[f.key])
  return (
    <div className="flex flex-col gap-2">
      <div className="grid grid-cols-2 sm:grid-cols-3 gap-2">
        {fields.map((f) => {
          const options = availableOptions(products, fields, filters, f.key)
          return (
            <label key={f.key} className="flex flex-col gap-1">
              <span className="text-xs text-neutral-500">{f.label}</span>
              <select
                value={filters[f.key] ?? ''}
                onChange={(e) => onChange(f.key, e.target.value)}
                aria-label={`Filter by ${f.label}`}
                className={`w-full ${inputFieldSurface} px-2 py-2 text-sm text-white`}
              >
                <option value="">All</option>
                {options.map((o) => (
                  <option key={o} value={o}>
                    {o}
                  </option>
                ))}
              </select>
            </label>
          )
        })}
      </div>
      {hasActive && (
        <button
          type="button"
          onClick={onClear}
          className="self-start text-xs text-neutral-500 hover:text-neutral-300 underline"
        >
          Clear all filters
        </button>
      )}
    </div>
  )
}
