import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    proxy: {
      // `vite dev` only: the app calls same-origin /api/v1 paths, which
      // the Dart server serves in production (it also serves web/dist).
      // Proxy them to the local server — must match its PORT (default 8080).
      '/api': 'http://localhost:8080',
    },
  },
})
