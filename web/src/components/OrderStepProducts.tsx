import { useEffect } from 'react'
import { Minus, Plus, X } from 'lucide-react'
import { ProductPicker } from './ProductPicker'
import { WizardCard } from './WizardCard'
import { WizardActions } from './WizardActions'
import { useOrderStore } from '../stores/useOrderStore'
import { useOrderItemsStore } from '../stores/useOrderItemsStore'
import { useFrameStore } from '../stores/useFrameStore'
import { useLensStore } from '../stores/useLensStore'
import { primaryButtonSurface, chipSubtleSurface } from '../theme/surfaces'
import { formatINR } from '../stores/orderUtils'
import type { Frame, Lens } from '../types'

// Wizard step 3: order lines — any mix of frames and lenses with
// quantities. A full-eyewear order is one frame line + one lens line;
// lines persist as they are added, so Next only advances.
export function OrderStepProducts() {
  const order = useOrderStore((s) => s.order)
  const goToStep = useOrderStore((s) => s.goToStep)
  const submitting = useOrderItemsStore((s) => s.submitting)
  const error = useOrderItemsStore((s) => s.error)
  const addItem = useOrderItemsStore((s) => s.addItem)
  const setQuantity = useOrderItemsStore((s) => s.setQuantity)
  const removeItem = useOrderItemsStore((s) => s.removeItem)
  const frames = useFrameStore((s) => s.frames)
  const lenses = useLensStore((s) => s.lenses)
  const loadingFrames = useFrameStore((s) => s.loading)
  const loadingLenses = useLensStore((s) => s.loading)
  const loadFrames = useFrameStore((s) => s.loadFrames)
  const loadLenses = useLensStore((s) => s.loadLenses)

  useEffect(() => {
    void loadFrames()
    void loadLenses()
  }, [loadFrames, loadLenses])

  const items = order?.items ?? []

  function productLabel(productId: string): string {
    const frame = frames.find((f: Frame) => f.id === productId)
    if (frame) return `${frame.brandName} ${frame.modelCode}`
    const lens = lenses.find((l: Lens) => l.id === productId)
    if (lens) return `${lens.brandName} ${lens.modelCode}`
    return 'Catalogue item'
  }

  return (
    <WizardCard
      title="Products"
      description="Add frames and lenses — a full eyewear is one frame line plus one lens line; quantities allowed."
    >
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div className="rounded-lg border border-navy-800 p-4">
          <h4 className="mb-3 text-sm font-medium text-neutral-300">
            Add a product
          </h4>
          <ProductPicker
            frames={frames}
            lenses={lenses}
            loading={loadingFrames || loadingLenses}
            submitting={submitting}
            onAdd={(type, productId, quantity) =>
              void addItem({ productType: type, productId, quantity })
            }
          />
        </div>

        <div className="rounded-lg border border-navy-800 p-4 flex flex-col">
          <h4 className="mb-3 text-sm font-medium text-neutral-300">
            Order lines ({items.length})
          </h4>
          {items.length === 0 ? (
            <p className="text-sm text-neutral-500">
              No items yet — add a frame, a lens, or both. You can also
              continue without items.
            </p>
          ) : (
            <ul className="flex flex-col gap-2 flex-1">
              {items.map((item) => (
                <li
                  key={item.id}
                  className="flex items-center gap-3 rounded-lg bg-white/[0.04] px-3 py-2.5"
                >
                  <div className="min-w-0 flex-1">
                    <p className="truncate text-sm text-neutral-200">
                      {productLabel(item.productId)}
                    </p>
                    <span
                      className={`mt-1 inline-block px-2 py-0.5 rounded-full text-xs ${chipSubtleSurface}`}
                    >
                      {item.productType}
                    </span>
                  </div>
                  <div className="flex items-center gap-1">
                    <button
                      type="button"
                      aria-label="Decrease quantity"
                      disabled={submitting || item.quantity <= 1}
                      onClick={() =>
                        void setQuantity(item.id, item.quantity - 1)
                      }
                      className="p-1.5 rounded-md text-neutral-400 hover:bg-navy-800 disabled:opacity-30"
                    >
                      <Minus className="w-4 h-4" />
                    </button>
                    <span className="w-6 text-center text-sm text-white">
                      {item.quantity}
                    </span>
                    <button
                      type="button"
                      aria-label="Increase quantity"
                      disabled={submitting}
                      onClick={() =>
                        void setQuantity(item.id, item.quantity + 1)
                      }
                      className="p-1.5 rounded-md text-neutral-400 hover:bg-navy-800 disabled:opacity-30"
                    >
                      <Plus className="w-4 h-4" />
                    </button>
                  </div>
                  <span className="w-20 text-right text-sm text-neutral-200">
                    {formatINR(item.lineTotal)}
                  </span>
                  <button
                    type="button"
                    aria-label="Remove line"
                    disabled={submitting}
                    onClick={() => void removeItem(item.id)}
                    className="p-1.5 rounded-md text-neutral-500 hover:text-red-300 hover:bg-navy-800 disabled:opacity-30"
                  >
                    <X className="w-4 h-4" />
                  </button>
                </li>
              ))}
            </ul>
          )}
          <div className="mt-4 flex items-center justify-between border-t border-navy-800 pt-3">
            <span className="text-sm text-neutral-400">Total</span>
            <span className="text-lg font-semibold text-white">
              {formatINR(order?.totalAmount ?? 0)}
            </span>
          </div>
        </div>
      </div>

      <WizardActions
        error={error}
        hint="Lines save as you add them — Next just moves on."
      >
        <button
          type="button"
          onClick={() => goToStep(4)}
          className={`px-5 py-2.5 rounded-lg ${primaryButtonSurface}`}
        >
          Next →
        </button>
      </WizardActions>
    </WizardCard>
  )
}
