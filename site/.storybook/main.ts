import { defineMain } from "@storybook-astro/framework/node";

// src/ からのパスを表示名にする。ui と _ui の段と [locale] のような動的な段は省き、ルートのページは Home と呼ぶ。
// 例: src/pages/[locale]/_ui/hero/mac/menu-bar.stories.ts → Pages/Home/Hero/Mac/MenuBar
function title(fileName: string) {
  const [layer = "", ...rest] = fileName
    .slice(fileName.lastIndexOf("/src/") + "/src/".length)
    .replace(/\.stories\.ts$/, "")
    .split("/");
  const ui = rest.findIndex((part) => part === "ui" || part === "_ui");
  const owner = rest.slice(0, Math.max(ui, 0)).filter((part) => !part.startsWith("["));
  const parts = [layer, ...(layer === "pages" && owner.length === 0 ? ["home"] : owner), ...rest.slice(ui + 1)];
  return parts
    .filter((part, index) => part !== parts[index - 1])
    .map((part) => part.replace(/(?:^|-)(\w)/g, (_, letter: string) => letter.toUpperCase()))
    .join("/");
}

export default defineMain({
  framework: { name: "@storybook-astro/framework", options: { storyRules: ".storybook/story-rules.ts" } },
  stories: ["../src/**/*.stories.ts"],
  experimental_indexers: async (indexers = []) =>
    indexers.map((indexer) => ({
      ...indexer,
      createIndex: (fileName, options) =>
        indexer.createIndex(fileName, { ...options, makeTitle: (userTitle) => userTitle ?? title(fileName) }),
    })),
});
