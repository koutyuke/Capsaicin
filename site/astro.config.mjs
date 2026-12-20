import process from "node:process";

import { defineConfig, fontProviders } from "astro/config";

import { defaultLocale, locales, strings } from "./src/shared/i18n/strings.ts";

const base = "/Capsaicin";

export default defineConfig({
  site: "https://koutyuke.github.io",
  base: process.env.NODE_ENV === "development" ? undefined : base,
  outDir: `./dist${base}`,
  i18n: {
    defaultLocale,
    locales: [...locales],
    routing: { prefixDefaultLocale: true },
  },
  fonts: [
    {
      provider: fontProviders.fontsource(),
      name: "Inter",
      cssVariable: "--font-inter",
      weights: [500, 600, 800],
      styles: ["normal"],
      subsets: ["latin"],
      fallbacks: ["system-ui", "Hiragino Sans", "sans-serif"],
    },
    {
      provider: fontProviders.google(),
      name: "Caveat",
      cssVariable: "--font-hand",
      weights: [600],
      styles: ["normal"],
      fallbacks: ["cursive"],
      options: {
        experimental: {
          glyphs: [...new Set(locales.flatMap((locale) => [...strings(locale).mac.hint]))],
        },
      },
    },
  ],
});
