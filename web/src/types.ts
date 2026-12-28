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
//
// Dropdown-driven fields are plain string labels, not closed unions:
// the option lists are managed in Settings → Dropdowns (see
// src/dropdowns.ts for the defaults and docs/features/
// dropdown_management.md). Membership in the effective list is
// enforced server-side on every write.

export type Salutation = string
export type Gender = string
export type AgeGroup = string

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

export type ConsultantRole = string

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

// --- Product: Frame ---

export type FrameCategory = string
export type FrameMaterial = string
export type FrameShape = string
export type FrameColor = string
export type WarrantyPeriod = string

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

export type LensType = string
export type LensMaterial = string
export type LensCoating = string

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

// --- Order ---

export type OrderStatus = 'draft' | 'confirmed' | 'cancelled'
export type OrderPriority = string
export type PaymentMethod = string
export type OrderItemType = 'frame' | 'lens'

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
