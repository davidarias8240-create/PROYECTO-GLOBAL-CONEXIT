import { defineConfig, loadEnv } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { fileURLToPath, URL } from 'node:url'

export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, '.', '')
  const phpProjectPath = (env.VITE_PHP_PROJECT_PATH || '/PROYECTO-GLOBAL-CONEXIT')
    .replace(/\/+$/, '')

  return {
    base: '/mini-erp/',
    plugins: [react(), tailwindcss()],
    server: {
      proxy: {
        '/backend': {
          target: 'http://localhost',
          changeOrigin: true,
          rewrite: (path) => path.replace(/^\/backend/, `${phpProjectPath}/backend`),
        },
      },
    },
    build: {
      outDir: '../dist',
      emptyOutDir: true,
    },
    resolve: {
      alias: {
        '@': fileURLToPath(new URL('./src', import.meta.url)),
      },
    },
  }
})