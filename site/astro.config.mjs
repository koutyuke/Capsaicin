import process from "node:process";

import { defineConfig, fontProviders } from "astro/config";

import { strings } from "./src/i18n/strings.ts";

const base = "/Capsaicin";

export default defineConfig({
  site: "https://koutyuke.github.io",
  base: process.env.NODE_ENV === "development" ? undefined : base,
  trailingSlash: "always",
  outDir: `./dist${base}`,
  i18n: {
    defaultLocale: "en",
    locales: ["en", "ja"],
  },
  fonts: [
    {
      provider: fontProviders.fontsource(),
      name: "Inter",
      cssVariable: "--font-inter",
      weights: [500, 600, 800],
      styles: ["normal"],
      subsets: ["latin"],
      fallbacks: ["system-ui", "sans-serif"],
    },
    {
      provider: fontProviders.google(),
      name: "Caveat",
      cssVariable: "--font-hand",
      weights: [600],
      styles: ["normal"],
      fallbacks: ["cursive"],
      // デモの手書きのヒントにしか使わないので、その文字だけを読み込む。
      options: {
        experimental: {
          glyphs: [...new Set(["en", "ja"].flatMap((locale) => [...strings(locale).mac.hint]))],
        },
      },
    },
  ],
});
