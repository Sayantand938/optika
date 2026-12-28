import { useMemo, useState } from 'react'
import { ProductFilterBar } from './ProductFilterBar'
import {
  inputFieldSurface,
  primaryButtonSurface,
} from '../theme/surfaces'
import type { Frame, Lens, OrderItemType } from '../types'
import { formatINR } from '../stores/orderUtils'
import {
  applyFilters,
  filtersFromProduct,
  FRAME_FILTER_FIELDS,
  LENS_FILTER_FIELDS,
  type ActiveFilters,
  type FilterField,
} from '../utils/productFilters'

interface ProductPickerProps {
  frames: Frame[]
  lenses: Lens[]
  loading: boolean
  submitting: boolean
  onAdd: (type: OrderItemType, productId: string, quantity: number) => void
}

const frameSpec = (f: Frame) => `${f.size} · ${f.frameShape} · ${f.frameColor}`
const lensSpec = (l: Lens) => `${l.lensType} · index ${l.lensIndex}`

// Product picker for wizard step 3 (spec v6): frame/lens toggle, faceted
// filter dropdowns with cascading suggestions, text search, quantity,
// Add. Clicking a product selects it AND prefills the filter dropdowns
// with its values (they agree with the active filters, so only unset
// fields fill). Selection state is component-local UI state (Rule 8).
export function ProductPicker({
  frames,
  lenses,
  loading,
  submitting,
  onAdd,
}: ProductPickerProps) {
  const [type, setType] = useState<OrderItemType>('frame')

  return (
    <div className="flex flex-col gap-3">
      <div className="flex gap-2">
        {(['frame', 'lens'] as const).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setType(t)}
            aria-pressed={type === t}
            className={`flex-1 rounded-lg px-3 py-2 text-sm font-medium transition-colors ${
              type === t
                ? 'bg-navy-700 text-white shadow-md shadow-black/40'
                : 'border border-navy-800 text-neutral-400 hover:bg-navy-800'
            }`}
          >
            {t === 'frame' ? 'Frame' : 'Lens'}
          </button>
        ))}
      </div>

      {/* key remounts the body on toggle, resetting filters/selection */}
      {type === 'frame' ? (
        <PickerBody
          key="frame"
          products={frames}
          fields={FRAME_FILTER_FIELDS}
          spec={frameSpec}
          loading={loading}
          submitting={submitting}
          onAdd={(id, qty) => onAdd('frame', id, qty)}
        />
      ) : (
        <PickerBody
          key="lens"
          products={lenses}
          fields={LENS_FILTER_FIELDS}
          spec={lensSpec}
          loading={loading}
          submitting={submitting}
          onAdd={(id, qty) => onAdd('lens', id, qty)}
        />
      )}
    </div>
  )
}

interface PickerBodyProps<T> {
  products: T[]
  fields: FilterField<T>[]
  spec: (product: T) => string
  loading: boolean
  submitting: boolean
  onAdd: (productId: string, quantity: number) => void
}

function PickerBody<T extends Frame | Lens>({
  products,
  fields,
  spec,
  loading,
  submitting,
  onAdd,
}: PickerBodyProps<T>) {
  const [search, setSearch] = useState('')
  const [filters, setFilters] = useState<ActiveFilters>({})
  const [selectedId, setSelectedId] = useState('')
  const [quantity, setQuantity] = useState('1')

  // Filters (AND) combined with the brand/model text search.
  const narrowed = useMemo(() => {
    const filtered = applyFilters(products, fields, filters)
    const q = search.trim().toLowerCase()
    if (!q) return filtered
    return filtered.filter((p) =>
      `${p.brandName} ${p.modelCode} ${spec(p)}`.toLowerCase().includes(q),
    )
  }, [products, fields, filters, search, spec])

  const qty = Math.max(1, Math.floor(Number(quantity)) || 1)

  function handleFilterChange(key: string, value: string) {
    setFilters((prev) => ({ ...prev, [key]: value }))
    setSelectedId('') // the selection may no longer be in the narrowed list
  }

  function handleSelect(product: T) {
    setSelectedId(product.id)
    // Prefill the dropdowns with the product's values — they agree with
    // the active filters, so only the unset fields actually fill.
    setFilters(filtersFromProduct(fields, product))
  }

  function handleAdd() {
    if (!selectedId || submitting) return
    onAdd(selectedId, qty)
    setSelectedId('')
    setQuantity('1')
    setFilters({})
  }

  return (
    <div className="flex flex-col gap-3">
      <ProductFilterBar
        products={products}
        fields={fields}
        filters={filters}
        onChange={handleFilterChange}
        onClear={() => {
          setFilters({})
          setSelectedId('')
        }}
      />

      <input
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        placeholder="Search brand or model…"
        aria-label="Search products"
        className={`w-full ${inputFieldSurface} px-3 py-2.5 text-white placeholder-neutral-600`}
      />

      <div className="max-h-64 overflow-y-auto rounded-lg border border-navy-800">
        {loading ? (
          <p className="p-3 text-sm text-neutral-500">Loading catalogue…</p>
        ) : narrowed.length === 0 ? (
          <p className="p-3 text-sm text-neutral-500">
            No products match — loosen the filters or add products from the
            Products page first.
          </p>
        ) : (
          narrowed.map((p) => (
            <button
              key={p.id}
              type="button"
              onClick={() => handleSelect(p)}
              aria-pressed={selectedId === p.id}
              className={`flex w-full items-center justify-between gap-2 px-3 py-2.5 text-left transition-colors ${
                selectedId === p.id
                  ? 'bg-navy-700 text-white'
                  : 'text-neutral-300 hover:bg-white/[0.06]'
              }`}
            >
              <span className="min-w-0">
                <span className="block truncate text-sm">
                  {p.brandName} {p.modelCode}
                </span>
                <span className="block truncate text-xs text-neutral-500">
                  {spec(p)}
                </span>
              </span>
              <span className="shrink-0 text-sm font-medium">
                {formatINR(p.offerPrice)}
              </span>
            </button>
          ))
        )}
      </div>

      <div className="flex items-center gap-2">
        <label className="flex items-center gap-2 text-sm text-neutral-400">
          Qty
          <input
            type="number"
            min={1}
            value={quantity}
            onChange={(e) => setQuantity(e.target.value)}
            aria-label="Quantity"
            className={`w-20 ${inputFieldSurface} px-3 py-2 text-white`}
          />
        </label>
        <button
          type="button"
          onClick={handleAdd}
          disabled={!selectedId || submitting}
          className={`flex-1 rounded-lg px-4 py-2.5 text-sm ${primaryButtonSurface} disabled:opacity-50 disabled:cursor-not-allowed`}
        >
          {submitting ? 'Adding…' : 'Add to order'}
        </button>
      </div>
    </div>
  )
}
