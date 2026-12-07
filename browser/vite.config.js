import { defineConfig } from "vite";

// Requests to /products and /checkout go to one of the backend examples (node, python, go, java, rust),
// so the page's traces continue into the backend's traces in Flowhawk.
const backend = process.env.BACKEND_URL || "http://localhost:8080";

export default defineConfig({
  // The session recorder is its own chunk, loaded only on pages that record.
  build: { chunkSizeWarningLimit: 1500 },
  server: { port: 5173, proxy: { "/products": backend, "/checkout": backend } },
  preview: { port: 5173, proxy: { "/products": backend, "/checkout": backend } },
});
