import { defineConfig } from 'vite';
import vue from '@vitejs/plugin-vue';

const proxy = {
  '/api': 'http://localhost:8080',
  '/health': 'http://localhost:8080',
  '^/o/[^/]+/reports/[^/]+\\.csv$': 'http://localhost:8080',
  '^/o/[^/]+/vehicles/import-template\\.csv$': 'http://localhost:8080'
};

export default defineConfig({
  plugins: [vue()],
  server: {
    port: 5173,
    // 允许通过内网穿透域名访问（Vite 默认拦截非 localhost 的 Host）
    allowedHosts: true,
    proxy
  },
  // 构建产物预览：公网穿透优先指向 4173，单文件加载比开发服务器快
  preview: {
    port: 4173,
    allowedHosts: true,
    proxy
  },
  build: {
    outDir: 'dist',
    sourcemap: false
  }
});
