import {
  LayoutDashboard,
  Package,
  Glasses,
  Users,
  Contact,
  Settings,
  type LucideIcon,
} from 'lucide-react'

export type PageId = 'dashboard' | 'orders' | 'products' | 'consultants' | 'customers' | 'settings'

export interface MenuItem {
  id: PageId
  label: string
  icon: LucideIcon
}

export const MENU_ITEMS: MenuItem[] = [
  { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
  { id: 'orders', label: 'Orders', icon: Package },
  { id: 'products', label: 'Products', icon: Glasses },
  { id: 'consultants', label: 'Consultants', icon: Users },
  { id: 'customers', label: 'Customers', icon: Contact },
  { id: 'settings', label: 'Settings', icon: Settings },
]

// --- Customer ---

export type Salutation = 'Mr.' | 'Ms.' | 'Mrs.' | 'Dr.'
export type Gender = 'Male' | 'Female' | 'Other'
export type AgeGroup = 'Child' | 'Teen' | 'Adult' | 'Senior'

export interface Customer {
  id: string
  salutation: Salutation
  firstName: string
  lastName: string
  gender: Gender
  ageGroup: AgeGroup
  phone1: string
  phone2?: string
  email?: string
  address?: string
}

/** Payload for POST/PUT /api/v1/customers (everything but the id). */
export type CustomerDraftInput = Omit<Customer, 'id'>

// --- Consultant ---

export type ConsultantRole = 'Optometrist' | 'Ophthalmologist'

export interface Consultant {
  id: string
  salutation: Salutation
  firstName: string
  lastName: string
  gender: Gender
  role: ConsultantRole
  phone1: string
  phone2?: string
  email?: string
  address?: string
  fees: number
}

/** Payload for POST/PUT /api/v1/consultants (everything but the id). */
export type ConsultantDraftInput = Omit<Consultant, 'id'>

// --- Form option lists (labels match the union values) ---

export const SALUTATION_OPTIONS: Salutation[] = ['Mr.', 'Ms.', 'Mrs.', 'Dr.']
export const GENDER_OPTIONS: Gender[] = ['Male', 'Female', 'Other']
export const AGE_GROUP_OPTIONS: AgeGroup[] = ['Child', 'Teen', 'Adult', 'Senior']
export const ROLE_OPTIONS: ConsultantRole[] = ['Optometrist', 'Ophthalmologist']

// --- Product: Frame ---

export type FrameCategory = 'Frame' | 'Sunglass'
export type FrameMaterial = 'Plastic' | 'TR90' | 'SHELL'
export type FrameShape = 'Square' | 'Round' | 'Hexa' | 'Cat Eye'
export type FrameColor = 'Red' | 'Green' | 'Blue'
export type WarrantyPeriod = '3M' | '6M' | '1Y' | '1.5Y'

export interface Frame {
  id: string
  brandName: string
  modelCode: string
  size: string
  frameCategory: FrameCategory
  gender: Gender
  frameMaterial: FrameMaterial
  frameShape: FrameShape
  frameColor: FrameColor
  warranty: WarrantyPeriod
  mrp: number
  offerPrice: number
  description: string
}

/**
 * Payload for POST/PUT /api/v1/frames. The description is derived by
 * the engine from the properties — never sent, never stored.
 */
export type FrameDraftInput = Omit<Frame, 'id' | 'description'>

// --- Product: Lens ---

export type LensType = 'Single Vision' | 'Bifocal' | 'Progressive'
export type LensMaterial = 'Blue Cut' | 'Blue Cut PG' | 'Hard Coat' | 'Photochromatic'
export type LensCoating = 'Blue' | 'Green'

export interface Lens {
  id: string
  brandName: string
  modelCode: string
  lensType: LensType
  lensMaterial: LensMaterial
  lensCoating: LensCoating
  lensIndex: number
  mrp: number
  offerPrice: number
  description: string
}

/**
 * Payload for POST/PUT /api/v1/lenses. The description is derived by
 * the engine from the properties — never sent, never stored.
 */
export type LensDraftInput = Omit<Lens, 'id' | 'description'>

export const LENS_TYPE_OPTIONS: LensType[] = ['Single Vision', 'Bifocal', 'Progressive']
export const LENS_MATERIAL_OPTIONS: LensMaterial[] = ['Blue Cut', 'Blue Cut PG', 'Hard Coat', 'Photochromatic']
export const LENS_COATING_OPTIONS: LensCoating[] = ['Blue', 'Green']

export const FRAME_CATEGORY_OPTIONS: FrameCategory[] = ['Frame', 'Sunglass']
export const FRAME_MATERIAL_OPTIONS: FrameMaterial[] = ['Plastic', 'TR90', 'SHELL']
export const FRAME_SHAPE_OPTIONS: FrameShape[] = ['Square', 'Round', 'Hexa', 'Cat Eye']
export const FRAME_COLOR_OPTIONS: FrameColor[] = ['Red', 'Green', 'Blue']
export const WARRANTY_OPTIONS: WarrantyPeriod[] = ['3M', '6M', '1Y', '1.5Y']

// --- Order ---

export type OrderStatus = 'draft' | 'confirmed' | 'cancelled'
export type OrderPriority = 'normal' | 'urgent'
export type PaymentMethod = 'cash' | 'upi' | 'card'
export type OrderItemType = 'frame' | 'lens'

export const ORDER_PRIORITY_OPTIONS: OrderPriority[] = ['normal', 'urgent']
export const PAYMENT_METHOD_OPTIONS: PaymentMethod[] = ['cash', 'upi', 'card']

// Owned by a single order — never reused from previous orders (no history).
export interface Prescription {
  odSph: number
  odCyl: number
  odAxis: number
  osSph: number
  osCyl: number
  osAxis: number
  pd: number
}

/** One product line on an order (wizard step 3). Quantity lives on the
 *  line, never on the product (AGENTS.md Rule 14); unitPrice is the
 *  server-side snapshot of the catalogue offer price at first add. */
export interface OrderItem {
  id: string
  orderId: string
  productType: OrderItemType
  productId: string
  quantity: number
  unitPrice: number
  lineTotal: number
}

export interface Order {
  id: string
  customerId: string
  orderDate: string // YYYY-MM-DD
  status: OrderStatus
  priority: OrderPriority
  notes?: string
  createdAt: string // ISO 8601
  consultantId: string | null
  consultationDate: string | null // YYYY-MM-DD
  prescription: Prescription | null
  orderPrefix: string
  orderSeq: number
  orderNumber: string // client-facing ID, e.g. "ABC-12"
  discount: number
  advance: number
  paymentMethod: PaymentMethod | null
}

/** Single-order API shape: the order plus its lines and derived totals.
 *  Every single-order endpoint returns this shape. */
export interface OrderDetail extends Order {
  items: OrderItem[]
  totalAmount: number
  balanceDue: number
}

export interface OrderDraftInput {
  customerId: string
  orderDate: string // YYYY-MM-DD
  orderPrefix?: string // server default 'ABC'
  orderSeq?: number // omit for auto (max+1 within the prefix)
  notes?: string
  priority?: OrderPriority // server default 'normal'
}

export interface OrderDetailsInput {
  walkIn: boolean
  consultantId?: string
  consultationDate?: string // YYYY-MM-DD
  prescription: Prescription
}

export interface OrderItemInput {
  productType: OrderItemType
  productId: string
  quantity: number
}

export interface OrderBillingInput {
  discount?: number
  advance?: number
  paymentMethod: PaymentMethod
}
