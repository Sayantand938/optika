import { useEffect, useState } from 'react'
import { Menu } from 'lucide-react'
import { Sidebar } from './components/Sidebar'
import { ComingSoon } from './components/ComingSoon'
import { CustomersPage } from './components/CustomersPage'
import { ConsultantsPage } from './components/ConsultantsPage'
import { CustomerFormPage } from './components/CustomerFormPage'
import { ConsultantFormPage } from './components/ConsultantFormPage'
import { CustomerPreviewPage } from './components/CustomerPreviewPage'
import { ConsultantPreviewPage } from './components/ConsultantPreviewPage'
import { ProductsPage, type ProductCategory } from './components/ProductsPage'
import { FrameFormPage } from './components/FrameFormPage'
import { LensFormPage } from './components/LensFormPage'
import { FramePreviewPage } from './components/FramePreviewPage'
import { LensPreviewPage } from './components/LensPreviewPage'
import { OrderWizardPage } from './components/OrderWizardPage'
import { OrdersPage } from './components/OrdersPage'
import { useOrderStore } from './stores/useOrderStore'
import { MENU_ITEMS, type PageId } from './types'

type EntityKind = 'customer' | 'consultant' | 'frame' | 'lens'
type FormScreen = {
  kind: EntityKind
  editId?: string
  /** Prefill for the create-from-wizard flow (combobox search text). */
  initialFirstName?: string
  /** Return to the order wizard and prefill the saved customer. */
  returnToWizard?: boolean
} | null
type PreviewTarget = { kind: EntityKind; id: string } | null

function App() {
  const [activePage, setActivePage] = useState<PageId>('dashboard')
  const [navOpen, setNavOpen] = useState(false)
  const [formScreen, setFormScreen] = useState<FormScreen>(null)
  const [preview, setPreview] = useState<PreviewTarget>(null)
  const [productCategory, setProductCategory] = useState<ProductCategory>('frame')
  // Orders tab shows the list by default; the wizard opens on demand.
  const [ordersView, setOrdersView] = useState<'list' | 'wizard'>('list')

  function handleNavigate(page: PageId) {
    setActivePage(page)
    setNavOpen(false)
    setFormScreen(null)
    setPreview(null)
    setOrdersView('list')
  }

  const activeItem = MENU_ITEMS.find((item) => item.id === activePage)

  // Escape closes the mobile drawer; the backdrop blocks touch-scroll
  // of the page behind it (touch-none on the backdrop element).
  useEffect(() => {
    if (!navOpen) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setNavOpen(false)
    }
    document.addEventListener('keydown', onKey)
    return () => document.removeEventListener('keydown', onKey)
  }, [navOpen])

  function openEdit(kind: EntityKind, id: string) {
    setFormScreen({ kind, editId: id })
    setPreview(null)
  }

  function renderPage() {
    if (formScreen?.kind === 'customer') {
      return (
        <CustomerFormPage
          editId={formScreen.editId}
          initialFirstName={formScreen.initialFirstName}
          onDone={(saved) => {
            const returnToWizard = formScreen.returnToWizard
            setFormScreen(null)
            if (returnToWizard && saved) {
              // Back to step 1 with the new customer already chosen.
              useOrderStore.getState().prefillCustomer(saved)
              setOrdersView('wizard')
              setActivePage('orders')
            }
          }}
        />
      )
    }
    if (formScreen?.kind === 'consultant') {
      return (
        <ConsultantFormPage
          editId={formScreen.editId}
          onDone={() => setFormScreen(null)}
        />
      )
    }
    if (formScreen?.kind === 'frame') {
      return (
        <FrameFormPage
          editId={formScreen.editId}
          onDone={() => setFormScreen(null)}
        />
      )
    }
    if (formScreen?.kind === 'lens') {
      return (
        <LensFormPage
          editId={formScreen.editId}
          onDone={() => setFormScreen(null)}
        />
      )
    }
    if (preview?.kind === 'customer') {
      return (
        <CustomerPreviewPage
          id={preview.id}
          onBack={() => setPreview(null)}
          onEdit={() => openEdit('customer', preview.id)}
        />
      )
    }
    if (preview?.kind === 'consultant') {
      return (
        <ConsultantPreviewPage
          id={preview.id}
          onBack={() => setPreview(null)}
          onEdit={() => openEdit('consultant', preview.id)}
        />
      )
    }
    if (preview?.kind === 'frame') {
      return (
        <FramePreviewPage
          id={preview.id}
          onBack={() => setPreview(null)}
          onEdit={() => openEdit('frame', preview.id)}
        />
      )
    }
    if (preview?.kind === 'lens') {
      return (
        <LensPreviewPage
          id={preview.id}
          onBack={() => setPreview(null)}
          onEdit={() => openEdit('lens', preview.id)}
        />
      )
    }
    switch (activePage) {
      case 'orders':
        return ordersView === 'wizard' ? (
          <OrderWizardPage
            onCreateCustomer={(query) =>
              setFormScreen({
                kind: 'customer',
                initialFirstName: query,
                returnToWizard: true,
              })
            }
            onExit={() => setOrdersView('list')}
          />
        ) : (
          <OrdersPage onNewOrder={() => setOrdersView('wizard')} />
        )
      case 'customers':
        return (
          <CustomersPage
            onAdd={() => setFormScreen({ kind: 'customer' })}
            onPreview={(id) => setPreview({ kind: 'customer', id })}
          />
        )
      case 'consultants':
        return (
          <ConsultantsPage
            onAdd={() => setFormScreen({ kind: 'consultant' })}
            onPreview={(id) => setPreview({ kind: 'consultant', id })}
          />
        )
      case 'products':
        return (
          <ProductsPage
            category={productCategory}
            onCategoryChange={setProductCategory}
            onAdd={() => setFormScreen({ kind: productCategory })}
            onPreview={(id) => setPreview({ kind: productCategory, id })}
          />
        )
      default:
        return <ComingSoon title={activeItem?.label ?? 'Unknown'} />
    }
  }

  return (
    <div className="flex h-dvh overflow-hidden bg-navy-950">
      {/* Mobile top bar — hamburger + brand + current page (below md) */}
      <div className="md:hidden fixed top-0 inset-x-0 z-30 h-14 flex items-center gap-3 px-4 bg-navy-950 border-b border-navy-800">
        <button
          type="button"
          onClick={() => setNavOpen(true)}
          aria-label="Open menu"
          className="p-2 -ml-2 rounded-lg text-neutral-200 hover:bg-navy-800 transition-colors"
        >
          <Menu className="w-6 h-6" />
        </button>
        <img src="/logo.png" alt="" className="w-7 h-7 shrink-0" />
        <span className="font-bold text-white truncate">
          {activeItem?.label ?? 'Optika'}
        </span>
      </div>

      {/* Drawer backdrop (mobile only) — touch-none blocks scroll of the
          page behind while the drawer is open. */}
      {navOpen && (
        <div
          className="md:hidden fixed inset-0 z-40 bg-black/60 touch-none"
          onClick={() => setNavOpen(false)}
        />
      )}

      <Sidebar
        activePage={activePage}
        onNavigate={handleNavigate}
        mobileOpen={navOpen}
        onClose={() => setNavOpen(false)}
      />
      <div className="flex-1 min-w-0 h-full flex flex-col pt-14 md:pt-0">
        {renderPage()}
      </div>
    </div>
  )
}

export default App
