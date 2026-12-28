import { inputFieldSurface } from '../theme/surfaces'

interface FormSelectProps {
  label: string
  value: string
  onChange: (value: string) => void
  options: readonly string[]
}

export function FormSelect({ label, value, onChange, options }: FormSelectProps) {
  return (
    <label className="flex flex-col gap-1.5">
      <span className="text-sm text-neutral-400">
        {label} <span className="text-neutral-400">*</span>
      </span>
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className={`w-full ${inputFieldSurface} px-3 py-2.5 text-white`}
      >
        {options.map((option) => (
          <option key={option} value={option}>
            {option}
          </option>
        ))}
      </select>
    </label>
  )
}
