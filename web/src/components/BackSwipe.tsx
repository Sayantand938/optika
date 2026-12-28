import { useRef, type ReactNode, type TouchEvent } from 'react'

interface BackSwipeProps {
  onBack: () => void
  children: ReactNode
}

/** Swipe-left-to-go-back wrapper (mobile). When a screen has a back
 *  action (preview pages, forms), a leftward swipe past the threshold
 *  triggers it — the same as tapping the back button. Touch only, so
 *  desktop mouse interaction is unaffected. */
export function BackSwipe({ onBack, children }: BackSwipeProps) {
  const startX = useRef<number | null>(null)

  function handleTouchStart(e: TouchEvent<HTMLDivElement>) {
    startX.current = e.touches[0].clientX
  }

  function handleTouchEnd(e: TouchEvent<HTMLDivElement>) {
    if (startX.current === null) return
    const dx = e.changedTouches[0].clientX - startX.current
    startX.current = null
    if (dx < -80) onBack()
  }

  function handleTouchCancel() {
    startX.current = null
  }

  return (
    <div
      className="flex-1 min-w-0 h-full flex flex-col"
      onTouchStart={handleTouchStart}
      onTouchEnd={handleTouchEnd}
      onTouchCancel={handleTouchCancel}
    >
      {children}
    </div>
  )
}
