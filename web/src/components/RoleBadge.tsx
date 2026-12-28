// Consultant role pill — mirrors app/lib/widgets/role_badge.dart.
// Ophthalmologist on the strong tone, Optometrist on the subtle tone.
// Used by the consultant table and the consultant preview header.

import { Pill } from './Pill'
import type { ConsultantRole } from '../types'

interface RoleBadgeProps {
  role: ConsultantRole
}

export function RoleBadge({ role }: RoleBadgeProps) {
  return (
    <Pill
      label={role}
      variant={role === 'Ophthalmologist' ? 'strong' : 'subtle'}
    />
  )
}
