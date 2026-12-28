import { useEffect, useMemo, useState } from 'react'
import { SearchBar } from './SearchBar'
import { AddButton } from './AddButton'
import { FrameTable } from './FrameTable'
import { LensTable } from './LensTable'
import { useFrameStore } from '../stores/useFrameStore'
import { useLensStore } from '../stores/useLensStore'

export type ProductCategory = 'frame' | 'lens'

interface ProductsPageProps {
  category: ProductCategory
  onCategoryChange: (category: ProductCategory) => void
  onAdd: () => void
  onPreview: (id: string) => void
}

export function ProductsPage({ category, onCategoryChange, onAdd, onPreview }: ProductsPageProps) {
  const frames = useFrameStore((s) => s.frames)
  const framesLoading = useFrameStore((s) => s.loading)
  const framesError = useFrameStore((s) => s.error)
  const loadFrames = useFrameStore((s) => s.loadFrames)
  const lenses = useLensStore((s) => s.lenses)
  const lensesLoading = useLensStore((s) => s.loading)
  const lensesError = useLensStore((s) => s.error)
  const loadLenses = useLensStore((s) => s.loadLenses)
  const [search, setSearch] = useState('')

  useEffect(() => {
    void loadFrames()
    void loadLenses()
  }, [loadFrames, loadLenses])

  const isFrame = category === 'frame'
  const loading = isFrame ? framesLoading : lensesLoading
  const error = isFrame ? framesError : lensesError

  const filteredFrames = useMemo(() => {
    if (!search.trim()) return frames
    const q = search.toLowerCase()
    return frames.filter(
      (f) =>
        f.brandName.toLowerCase().includes(q) ||
        f.modelCode.toLowerCase().includes(q) ||
        f.size.toLowerCase().includes(q) ||
        f.frameCategory.toLowerCase().includes(q) ||
        f.gender.toLowerCase().includes(q) ||
        f.frameMaterial.toLowerCase().includes(q) ||
        f.frameShape.toLowerCase().includes(q) ||
        f.frameColor.toLowerCase().includes(q) ||
        f.warranty.toLowerCase().includes(q),
    )
  }, [frames, search])

  const filteredLenses = useMemo(() => {
    if (!search.trim()) return lenses
    const q = search.toLowerCase()
    return lenses.filter(
      (l) =>
        l.brandName.toLowerCase().includes(q) ||
        l.modelCode.toLowerCase().includes(q) ||
        l.lensType.toLowerCase().includes(q) ||
        l.lensMaterial.toLowerCase().includes(q) ||
        l.lensCoating.toLowerCase().includes(q),
    )
  }, [lenses, search])

  const filteredCount = isFrame ? filteredFrames.length : filteredLenses.length
  const totalCount = isFrame ? frames.length : lenses.length
  const noun = isFrame ? 'frames' : 'lenses'

  return (
    <div className="flex-1 min-w-0 h-full overflow-hidden flex flex-col bg-navy-950 p-4 md:p-8">
      <div className="mb-6 flex flex-wrap items-center justify-between gap-4">
        <div>
          <h2 className="text-2xl font-bold text-white mb-1">Products</h2>
          <p className="text-neutral-500 text-sm">
            {filteredCount} of {totalCount} {noun}
          </p>
        </div>
        <div className="inline-flex rounded-lg bg-navy-800 p-1 shadow-md shadow-black/40">
          {(['frame', 'lens'] as const).map((c) => (
            <button
              key={c}
              type="button"
              onClick={() => onCategoryChange(c)}
              className={`px-4 py-2 rounded-md text-sm font-medium transition-colors ${
                category === c
                  ? 'bg-navy-700 text-white shadow-sm shadow-black/40'
                  : 'text-neutral-400 hover:text-neutral-200'
              }`}
            >
              {c === 'frame' ? 'Frames' : 'Lenses'}
            </button>
          ))}
        </div>
      </div>

      <div className="mb-4 flex items-stretch gap-3">
        <div className="flex-1">
          <SearchBar
            value={search}
            onChange={setSearch}
            placeholder={
              isFrame
                ? 'Search by brand, model, size...'
                : 'Search by brand, model, type, material...'
            }
          />
        </div>
        <AddButton onClick={onAdd} label={isFrame ? 'Add frame' : 'Add lens'} />
      </div>

      {error && <p className="mb-4 text-sm text-red-400">{error}</p>}
      {loading && totalCount === 0 ? (
        <p className="text-neutral-400">Loading products…</p>
      ) : isFrame ? (
        <FrameTable frames={filteredFrames} onRowClick={onPreview} />
      ) : (
        <LensTable lenses={filteredLenses} onRowClick={onPreview} />
      )}
    </div>
  )
}
