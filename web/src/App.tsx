import { useState } from 'react'
import { Sidebar } from './components/Sidebar'
import { BottomNav } from './components/BottomNav'
import { BackSwipe } from './components/BackSwipe'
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
import { SettingsPage } from './components/SettingsPage'
import { resetOrderWizard } from './stores/resetOrderWizard'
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
  const [formScreen, setFormScreen] = useState<FormScreen>(null)
  const [preview, setPreview] = useState<PreviewTarget>(null)
  const [productCategory, setProductCategory] = useState<ProductCategory>('frame')
  // Orders tab shows the list by default; the wizard opens on demand.
  const [ordersView, setOrdersView] = useState<'list' | 'wizard'>('list')

  function handleNavigate(page: PageId) {
    setActivePage(page)
    setFormScreen(null)
    setPreview(null)
    setOrdersView('list')
  }

  const activeItem = MENU_ITEMS.find((item) => item.id === activePage)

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
          <OrdersPage
            onNewOrder={() => {
              // Fresh wizard every time: without this, reopening after
              // exiting mid-flow restored the previous step and draft.
              resetOrderWizard()
              setOrdersView('wizard')
            }}
          />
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
      case 'settings':
        return <SettingsPage />
      default:
        return <ComingSoon title={activeItem?.label ?? 'Unknown'} />
    }
  }

  return (
    <div className="flex h-dvh overflow-hidden bg-navy-950">
      {/* Side rail on big screens (md and up); small screens get the
          bottom navigation instead. */}
      <Sidebar activePage={activePage} onNavigate={handleNavigate} />
      <div className="flex-1 min-w-0 h-full flex flex-col overflow-hidden">
        {/* Swipe left goes back on screens that have a back action
            (forms, previews) — same as their back/cancel button. */}
        {formScreen != null || preview != null ? (
          <BackSwipe
            onBack={
              formScreen != null
                ? () => setFormScreen(null)
                : () => setPreview(null)
            }
          >
            {renderPage()}
          </BackSwipe>
        ) : (
          renderPage()
        )}
        {/* Bottom navigation on small screens (below md) */}
        <BottomNav activePage={activePage} onNavigate={handleNavigate} />
      </div>
    </div>
  )
}

export default App
