import inertia from '@inertiajs/vite'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'
import RubyPlugin from 'vite-plugin-ruby'
import vue from '@vitejs/plugin-vue'
import ui from '@nuxt/ui/vite'

export default defineConfig({
  plugins: [
    inertia(),
    tailwindcss(),
    RubyPlugin(),
    vue(),
    ui({
      inertia: true,
    })
  ],
})
