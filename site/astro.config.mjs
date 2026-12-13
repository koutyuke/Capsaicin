import { defineConfig } from "astro/config";

export default defineConfig({
  site: "https://koutyuke.github.io",
  base: "/Capsaicin",
  trailingSlash: "always",
  // 公開先と同じ /Capsaicin/ の配下に出し、参照切れの検査では dist をサーバーのルートにする。
  outDir: "./dist/Capsaicin",
  i18n: {
    defaultLocale: "en",
    locales: ["en", "ja"],
  },
});
