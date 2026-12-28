import { Construction } from 'lucide-react'
import { CardDecor } from './CardDecor'
import { cardShadow, navyCardGradient } from '../theme/surfaces'

interface ComingSoonProps {
  title: string
}

export function ComingSoon({ title }: ComingSoonProps) {
  return (
    <div className="flex-1 flex items-center justify-center bg-navy-950 p-4 md:p-8">
      <div
        className={`relative overflow-hidden rounded-xl ${navyCardGradient} px-6 py-10 md:px-16 md:py-14 ${cardShadow}`}
      >
        <CardDecor />
        <div className="relative text-center">
          <div className="w-20 h-20 mx-auto mb-6 rounded-2xl bg-navy-800 flex items-center justify-center">
            <Construction className="w-10 h-10 text-neutral-400" />
          </div>
          <h2 className="text-3xl font-bold text-white mb-3">{title}</h2>
          <p className="text-neutral-500 text-lg">Coming Soon</p>
        </div>
      </div>
    </div>
  )
}
