import { useMemo, useState } from 'react'
import {
  inputFieldSurface,
  primaryButtonSurface,
} from '../theme/surfaces'
import type { Frame, Lens, OrderItemType } from '../types'
import { formatINR } from '../stores/orderUtils'

interface ProductPickerProps {
  frames: Frame[]
  lenses: Lens[]
  loading: boolean
  submitting: boolean
  onAdd: (type: OrderItemType, productId: string, quantity: number) => void
}

interface PickerOption {
  id: string
  label: string
  spec: string
  price: number
}

// Product picker for wizard step 3: frame/lens toggle, type-to-filter
// search, quantity, Add. The selection state is component-local UI state
// (AGENTS.md Rule 8) — lines themselves persist via the items store.
export function ProductPicker({
  frames,
  lenses,
  loading,
  submitting,
  onAdd,
}: ProductPickerProps) {
  const [type, setType] = useState<OrderItemType>('frame')
  const [search, setSearch] = useState('')
  const [selectedId, setSelectedId] = useState('')
  const [quantity, setQuantity] = useState('1')

  const options = useMemo<PickerOption[]>(() => {
    const list: PickerOption[] =
      type === 'frame'
        ? frames.map((f) => ({
            id: f.id,
            label: `${f.brandName} ${f.modelCode}`,
            spec: `${f.size} · ${f.frameShape} · ${f.frameColor}`,
            price: f.offerPrice,
          }))
        : lenses.map((l) => ({
            id: l.id,
            label: `${l.brandName} ${l.modelCode}`,
            spec: `${l.lensType} · index ${l.lensIndex}`,
            price: l.offerPrice,
          }))
    const q = search.trim().toLowerCase()
    if (!q) return list
    return list.filter((o) =>
      `${o.label} ${o.spec}`.toLowerCase().includes(q),
    )
  }, [type, frames, lenses, search])

  const qty = Math.max(1, Math.floor(Number(quantity)) || 1)

  function switchType(next: OrderItemType) {
    setType(next)
    setSelectedId('')
  }

  function handleAdd() {
    if (!selectedId || submitting) return
    onAdd(type, selectedId, qty)
    setSelectedId('')
    setQuantity('1')
  }

  return (
    <div className="flex flex-col gap-3">
      <div className="flex gap-2">
        {(['frame', 'lens'] as const).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => switchType(t)}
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

      <input
        value={search}
        onChange={(e) => setSearch(e.target.value)}
        placeholder={`Search ${type === 'frame' ? 'frames' : 'lenses'}…`}
        aria-label="Search products"
        className={`w-full ${inputFieldSurface} px-3 py-2.5 text-white placeholder-neutral-600`}
      />

      <div className="max-h-64 overflow-y-auto rounded-lg border border-navy-800">
        {loading ? (
          <p className="p-3 text-sm text-neutral-500">Loading catalogue…</p>
        ) : options.length === 0 ? (
          <p className="p-3 text-sm text-neutral-500">
            No {type === 'frame' ? 'frames' : 'lenses'} match — add products
            from the Products page first.
          </p>
        ) : (
          options.map((o) => (
            <button
              key={o.id}
              type="button"
              onClick={() => setSelectedId(o.id)}
              aria-pressed={selectedId === o.id}
              className={`flex w-full items-center justify-between gap-2 px-3 py-2.5 text-left transition-colors ${
                selectedId === o.id
                  ? 'bg-navy-700 text-white'
                  : 'text-neutral-300 hover:bg-white/[0.06]'
              }`}
            >
              <span className="min-w-0">
                <span className="block truncate text-sm">{o.label}</span>
                <span className="block truncate text-xs text-neutral-500">
                  {o.spec}
                </span>
              </span>
              <span className="shrink-0 text-sm font-medium">
                {formatINR(o.price)}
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
