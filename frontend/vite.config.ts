import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import path from 'path';

// The local Django development server runs on 127.0.0.1:8000 by default.
const apiTarget = process.env.VITE_API_PROXY_TARGET ?? 'http://127.0.0.1:8000';

// https://vitejs.dev/config/
export default defineConfig(({ command }) => {
  const buildNumber = command === 'build' ? String(Date.now()) : 'dev';
  return {
    plugins: [
      react(),
      {
        name: 'argus-build-number',
        transformIndexHtml(html) {
          return html.replace(
            '</head>',
            `  <meta name="argus-build-number" content="${buildNumber}">\n  </head>`,
          );
        },
      },
    ],
    define: {
      __ARGUS_BUILD_NUMBER__: JSON.stringify(buildNumber),
    },
    resolve: {
      alias: {
        '@': path.resolve(import.meta.dirname, './src'),
      },
    },
    server: {
      port: 5173,
      host: true,
      // Proxy automático para a API Django Ninja em desenvolvimento (evita problemas de CORS)
      proxy: {
        '/api/v1': {
          target: apiTarget,
          changeOrigin: true,
          xfwd: true,
          secure: false,
        },
        '/accounts': {
          target: apiTarget,
          changeOrigin: true,
          xfwd: true,
          secure: false,
        },
      },
    },
  };
});
