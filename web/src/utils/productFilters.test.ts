import { describe, expect, it } from 'vitest'

import type { Frame } from '../types'
import {
  applyFilters,
  availableOptions,
  filtersFromProduct,
  FRAME_FILTER_FIELDS,
} from './productFilters'

// Tests for the v6 faceted product filters (pure logic — no server).

function makeFrame(overrides: Partial<Frame> = {}): Frame {
  return {
    id: 'f1',
    brandName: 'Optika',
    modelCode: 'M1',
    size: 'M',
    frameCategory: 'Frame',
    gender: 'Male',
    frameMaterial: 'TR90',
    frameShape: 'Square',
    frameColor: 'Black',
    warranty: '1Y',
    mrp: 1000,
    offerPrice: 800,
    description: '',
    ...overrides,
  }
}

const catalogue = [
  makeFrame({ id: 'f1', frameColor: 'Black', frameShape: 'Square' }),
  makeFrame({ id: 'f2', frameColor: 'Blue', frameShape: 'Round' }),
  makeFrame({ id: 'f3', frameColor: 'Black', frameShape: 'Round' }),
]

describe('applyFilters', () => {
  it('returns everything when no filter is set', () => {
    expect(applyFilters(catalogue, FRAME_FILTER_FIELDS, {})).toHaveLength(3)
    expect(
      applyFilters(catalogue, FRAME_FILTER_FIELDS, { frameColor: '' }),
    ).toHaveLength(3)
  })

  it('narrows to products matching every active filter', () => {
    const result = applyFilters(catalogue, FRAME_FILTER_FIELDS, {
      frameColor: 'Black',
      frameShape: 'Round',
    })
    expect(result.map((f) => f.id)).toEqual(['f3'])
  })
})

describe('availableOptions — cascading suggestions', () => {
  it('only offers values still possible given the other filters', () => {
    // With shape=Round active, the color dropdown should not offer
    // colors that only exist on Square frames... both colors exist on
    // Round here, so narrow by material instead.
    const withMaterial = [
      ...catalogue,
      makeFrame({ id: 'f4', frameMaterial: 'SHELL', frameColor: 'Red' }),
    ]
    const options = availableOptions(
      withMaterial,
      FRAME_FILTER_FIELDS,
      { frameMaterial: 'TR90' },
      'frameColor',
    )
    expect(options).toEqual(['Black', 'Blue'])
  })

  it('always includes the field’s own current value', () => {
    const options = availableOptions(
      catalogue,
      FRAME_FILTER_FIELDS,
      { frameColor: 'Black', frameShape: 'Square' },
      'frameColor',
    )
    // Black is chosen; even though only f1 matches shape=Square, the
    // chosen value must remain selectable in its own dropdown.
    expect(options).toContain('Black')
  })

  it('sorts numeric-looking options numerically', () => {
    const lenses = [
      { id: 'l1', lensIndex: 1.67 },
      { id: 'l2', lensIndex: 1.5 },
      { id: 'l3', lensIndex: 1.56 },
    ]
    const fields = [
      { key: 'lensIndex', label: 'Index', get: (l: { lensIndex: number }) => String(l.lensIndex) },
    ]
    expect(availableOptions(lenses, fields, {}, 'lensIndex')).toEqual([
      '1.5',
      '1.56',
      '1.67',
    ])
  })
})

describe('filtersFromProduct', () => {
  it('prefills every field from the chosen product', () => {
    const filters = filtersFromProduct(FRAME_FILTER_FIELDS, catalogue[1])
    expect(filters.frameColor).toBe('Blue')
    expect(filters.frameShape).toBe('Round')
    expect(filters.frameMaterial).toBe('TR90')
  })
})
