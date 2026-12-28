import type { Prescription } from '../types'

// Shared helpers for the order wizard stores (kept in their own file so
// every store stays under the 300-line limit, AGENTS.md Rule 3).

export type PrescriptionField = keyof Prescription

export function todayStr(): string {
  const d = new Date()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${d.getFullYear()}-${m}-${day}`
}

export function messageOf(e: unknown, fallback: string): string {
  return e instanceof Error ? e.message : fallback
}

export const emptyPrescription = (): Record<PrescriptionField, string> => ({
  odSph: '',
  odCyl: '',
  odAxis: '',
  osSph: '',
  osCyl: '',
  osAxis: '',
  pd: '',
})

/** Rupee formatting, matching the rest of the app (₹ + en-IN grouping). */
export function formatINR(value: number): string {
  return `₹${value.toLocaleString('en-IN')}`
}

/** One-line prescription rendering for summaries. */
export function formatPrescription(p: Prescription): string {
  return `OD ${p.odSph} / ${p.odCyl} × ${p.odAxis}   OS ${p.osSph} / ${p.osCyl} × ${p.osAxis}   PD ${p.pd}`
}
