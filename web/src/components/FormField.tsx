import { inputFieldSurface } from '../theme/surfaces'

interface FormFieldProps {
  label: string
  value: string
  onChange: (value: string) => void
  type?: 'text' | 'email' | 'tel' | 'number' | 'date'
  placeholder?: string
  required?: boolean
  min?: number
  max?: string
  step?: number
  multiline?: boolean
  fullWidth?: boolean
  readOnly?: boolean
}

const inputClass = `w-full ${inputFieldSurface} px-3 py-2.5 text-white placeholder-neutral-600`

const readOnlyInputClass =
  'w-full bg-neutral-800 rounded-lg border border-neutral-800 px-3 py-2.5 text-neutral-300 placeholder-neutral-600 focus:outline-none cursor-default'

export function FormField({
  label,
  value,
  onChange,
  type = 'text',
  placeholder,
  required = false,
  min,
  max,
  step,
  multiline = false,
  fullWidth = false,
  readOnly = false,
}: FormFieldProps) {
  return (
    <label className={`flex flex-col gap-1.5 ${fullWidth ? 'md:col-span-2' : ''}`}>
      <span className="text-sm text-neutral-400">
        {label}{' '}
        {readOnly ? (
          <span className="text-xs text-neutral-600">(auto-generated)</span>
        ) : required ? (
          <span className="text-neutral-400">*</span>
        ) : (
          <span className="text-xs text-neutral-600">(optional)</span>
        )}
      </span>
      {multiline ? (
        <textarea
          rows={3}
          value={value}
          onChange={(e) => onChange(e.target.value)}
          placeholder={placeholder}
          className={inputClass}
        />
      ) : (
        <input
          type={type}
          value={value}
          onChange={(e) => onChange(e.target.value)}
          placeholder={placeholder}
          required={required}
          min={min}
          max={max}
          step={step}
          readOnly={readOnly}
          className={readOnly ? readOnlyInputClass : inputClass}
        />
      )}
    </label>
  )
}
