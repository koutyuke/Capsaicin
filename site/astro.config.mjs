import process from "node:process";

import { defineConfig, fontProviders } from "astro/config";

import { locales, strings } from "./src/shared/i18n/strings.ts";

const base = "/Capsaicin";

export default defineConfig({
  site: "https://koutyuke.github.io",
  base: process.env.NODE_ENV === "development" ? undefined : base,
  trailingSlash: "always",
  outDir: `./dist${base}`,
  i18n: {
    defaultLocale: locales[0],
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
      // macOS 版 Chrome で日本語の太さが W3 と W6 に限られないよう、sans-serif より先に Hiragino Sans を指定する。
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
