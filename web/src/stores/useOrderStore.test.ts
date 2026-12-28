import { beforeEach, describe, expect, it, vi } from 'vitest'

import { apiGet } from '../api/client'
import { useOrderStore } from './useOrderStore'

vi.mock('../api/client', () => ({
  apiGet: vi.fn(),
  apiPost: vi.fn(),
}))

const mockedApiGet = vi.mocked(apiGet)

interface SeqResponse {
  prefix: string
  nextSeq: number
}

/** A promise whose resolution the test controls, to reorder responses. */
function deferred<T>() {
  let resolve!: (value: T) => void
  let reject!: (reason?: unknown) => void
  const promise = new Promise<T>((res, rej) => {
    resolve = res
    reject = rej
  })
  return { promise, resolve, reject }
}

beforeEach(() => {
  vi.clearAllMocks()
  useOrderStore.getState().reset()
})

describe('loadNextSeq — prefix/seq race (regression)', () => {
  it('discards a stale response for an earlier prefix', async () => {
    const stale = deferred<SeqResponse>()
    const fresh = deferred<SeqResponse>()
    mockedApiGet
      .mockImplementationOnce(() => stale.promise) // mount fetch, prefix ABC
      .mockImplementationOnce(() => fresh.promise) // blur fetch, prefix XYZ

    useOrderStore.getState().setOrderPrefix('ABC')
    const first = useOrderStore.getState().loadNextSeq()
    useOrderStore.getState().setOrderPrefix('XYZ')
    const second = useOrderStore.getState().loadNextSeq()

    // The new prefix's fetch resolves first and fills the field.
    fresh.resolve({ prefix: 'XYZ', nextSeq: 5 })
    await second
    expect(useOrderStore.getState().orderSeq).toBe('5')

    // The stale ABC response arrives late — it must not clobber the
    // XYZ seq. (Before the fix it passed the lastAutoSeq guard and
    // overwrote the field with 99.)
    stale.resolve({ prefix: 'ABC', nextSeq: 99 })
    await first
    expect(useOrderStore.getState().orderSeq).toBe('5')
    expect(useOrderStore.getState().lastAutoSeq).toBe('5')
  })

  it('never clobbers a manually edited seq with an auto value', async () => {
    const pending = deferred<SeqResponse>()
    mockedApiGet.mockImplementationOnce(() => pending.promise)

    const load = useOrderStore.getState().loadNextSeq()
    useOrderStore.getState().setOrderSeq('42') // typed while fetch in flight
    pending.resolve({ prefix: 'ABC', nextSeq: 5 })
    await load

    expect(useOrderStore.getState().orderSeq).toBe('42')
  })
})

describe('setOrderPrefix — auto-seq invalidation (regression)', () => {
  it('clears an auto-filled seq when the prefix changes', async () => {
    mockedApiGet.mockResolvedValueOnce({ prefix: 'ABC', nextSeq: 5 })
    await useOrderStore.getState().loadNextSeq()
    expect(useOrderStore.getState().orderSeq).toBe('5')

    useOrderStore.getState().setOrderPrefix('XYZ')
    expect(useOrderStore.getState().orderSeq).toBe('')
    expect(useOrderStore.getState().lastAutoSeq).toBe('')
  })

  it('keeps a manually typed seq when the prefix changes', async () => {
    mockedApiGet.mockResolvedValueOnce({ prefix: 'ABC', nextSeq: 5 })
    await useOrderStore.getState().loadNextSeq()
    useOrderStore.getState().setOrderSeq('7') // user overrides the auto value

    useOrderStore.getState().setOrderPrefix('XYZ')
    expect(useOrderStore.getState().orderSeq).toBe('7')
  })
})
