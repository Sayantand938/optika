import { FormField } from './FormField'
import type { Prescription } from '../types'

type PrescriptionField = keyof Prescription

interface PrescriptionInputProps {
  values: Record<PrescriptionField, string>
  onChange: (field: PrescriptionField, value: string) => void
}

// Prescription grid: OD (right eye) and OS (left eye) each with
// SPH / CYL / AXIS, plus PD. Every order gets its own prescription —
// no history, no reuse (docs/features/order_wizard.md).
export function PrescriptionInput({ values, onChange }: PrescriptionInputProps) {
  return (
    <fieldset className="col-span-1 md:col-span-2 rounded-lg border border-navy-800 p-4">
      <legend className="px-2 text-sm text-neutral-400">
        Prescription <span className="text-neutral-400">*</span>
      </legend>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
        <EyeFields
          title="Right eye (OD)"
          prefix="od"
          values={values}
          onChange={onChange}
        />
        <EyeFields
          title="Left eye (OS)"
          prefix="os"
          values={values}
          onChange={onChange}
        />
        <FormField
          label="PD (mm)"
          type="number"
          value={values.pd}
          onChange={(v) => onChange('pd', v)}
          required
          min={20}
          max="80"
          step={0.5}
          placeholder="62"
        />
      </div>
    </fieldset>
  )
}

interface EyeFieldsProps {
  title: string
  prefix: 'od' | 'os'
  values: Record<PrescriptionField, string>
  onChange: (field: PrescriptionField, value: string) => void
}

function EyeFields({ title, prefix, values, onChange }: EyeFieldsProps) {
  const sph = `${prefix}Sph` as PrescriptionField
  const cyl = `${prefix}Cyl` as PrescriptionField
  const axis = `${prefix}Axis` as PrescriptionField
  return (
    <div className="rounded-lg bg-navy-900/50 p-3 flex flex-col gap-3">
      <span className="text-[13px] font-medium text-neutral-400">
        {title}
      </span>
      <FormField
        label="SPH"
        type="number"
        value={values[sph]}
        onChange={(v) => onChange(sph, v)}
        required
        min={-20}
        max="20"
        step={0.25}
        placeholder="-2.25"
      />
      <FormField
        label="CYL"
        type="number"
        value={values[cyl]}
        onChange={(v) => onChange(cyl, v)}
        required
        min={-10}
        max="10"
        step={0.25}
        placeholder="-0.75"
      />
      <FormField
        label="AXIS"
        type="number"
        value={values[axis]}
        onChange={(v) => onChange(axis, v)}
        required
        min={1}
        max="180"
        step={1}
        placeholder="90"
      />
    </div>
  )
}
