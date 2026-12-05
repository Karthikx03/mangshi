import { defineConfig } from "@lovable.dev/vite-tanstack-config";
import { nitro } from "nitro/vite";

// Vercel sets VERCEL=1 during its builds. There the app is packaged by Nitro as a
// Vercel Function; everywhere else it keeps the Cloudflare Workers build (wrangler deploy).
const onVercel = Boolean(process.env.VERCEL);

export default defineConfig({
  tanstackStart: {
    server: { entry: "server" },
  },
  ...(onVercel ? { cloudflare: false as const, plugins: [nitro({ preset: "vercel" })] } : {}),
});
