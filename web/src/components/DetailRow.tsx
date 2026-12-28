interface DetailRowProps {
  label: string
  value?: string | null
  fullWidth?: boolean
}

export function DetailRow({ label, value, fullWidth = false }: DetailRowProps) {
  return (
    <div className={`py-3 ${fullWidth ? 'md:col-span-2' : ''}`}>
      <div className="text-[13px] text-neutral-400 mb-1">
        {label}
      </div>
      <div className="text-base text-neutral-100">
        {value && value.trim() ? value : '—'}
      </div>
    </div>
  )
}
