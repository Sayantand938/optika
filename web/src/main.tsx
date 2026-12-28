import { StrictMode } from 'react'
import { createRoot } from 'react-dom/client'
import './index.css'
import App from './App.tsx'
import { applyStoredTheme } from './stores/useThemeStore'

// Apply the persisted theme before the first render (no flash of the
// default navy), then remove the brand splash (index.html).
applyStoredTheme()
document.getElementById('splash')?.remove()

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <App />
  </StrictMode>,
)
