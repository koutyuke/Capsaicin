import { defineStoryRules } from "@storybook-astro/framework/node";

// storybook dev は astro:i18n を読み込まないので、コンポーネントが使う関数だけを差し替える。
export default defineStoryRules({
  rules: [
    {
      match: "*",
      use: ({ mock }) => {
        mock("astro:i18n", () => ({
          getRelativeLocaleUrl: (locale: string, path = "") => `/${locale}/${path}`,
        }));
      },
    },
  ],
});
