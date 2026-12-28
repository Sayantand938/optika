// Web-side mirror of the engine's DropdownCatalog (the engine is Dart
// and cannot be imported here — AGENTS.md Rule 2). These defaults are
// the fallback while the managed lists are unavailable (migration not
// yet applied) and match the seed data of the dropdown_options table.
// See docs/features/dropdown_management.md.

export interface DropdownGroup {
  key: string
  displayName: string
  labels: string[]
}

/** The 14 manageable dropdowns, in display order. */
export const DROPDOWN_KEYS = [
  'salutation',
  'gender',
  'age_group',
  'role',
  'frame_category',
  'frame_material',
  'frame_shape',
  'frame_color',
  'warranty',
  'lens_type',
  'lens_material',
  'lens_coating',
  'order_priority',
  'payment_method',
] as const

export const DROPDOWN_DISPLAY_NAMES: Record<string, string> = {
  salutation: 'Salutation',
  gender: 'Gender',
  age_group: 'Age Group',
  role: 'Role',
  frame_category: 'Frame Category',
  frame_material: 'Frame Material',
  frame_shape: 'Frame Shape',
  frame_color: 'Frame Color',
  warranty: 'Warranty',
  lens_type: 'Lens Type',
  lens_material: 'Lens Material',
  lens_coating: 'Lens Coating',
  order_priority: 'Order Priority',
  payment_method: 'Payment Method',
}

export const DROPDOWN_DEFAULTS: Record<string, string[]> = {
  salutation: ['Mr.', 'Ms.', 'Mrs.', 'Dr.'],
  gender: ['Male', 'Female', 'Other'],
  age_group: ['Child', 'Teen', 'Adult', 'Senior'],
  role: ['Optometrist', 'Ophthalmologist'],
  frame_category: ['Frame', 'Sunglass'],
  frame_material: ['Plastic', 'TR90', 'SHELL'],
  frame_shape: ['Square', 'Round', 'Hexa', 'Cat Eye'],
  frame_color: ['Red', 'Green', 'Blue'],
  warranty: ['3M', '6M', '1Y', '1.5Y'],
  lens_type: ['Single Vision', 'Bifocal', 'Progressive'],
  lens_material: ['Blue Cut', 'Blue Cut PG', 'Hard Coat', 'Photochromatic'],
  lens_coating: ['Blue', 'Green'],
  order_priority: ['normal', 'urgent'],
  payment_method: ['cash', 'upi', 'card'],
}

/** The default labels for a key (empty list for an unknown key). */
export function defaultLabels(key: string): string[] {
  return DROPDOWN_DEFAULTS[key] ?? []
}
