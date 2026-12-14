import { defineMain } from "@storybook-astro/framework/node";

export default defineMain({
  framework: { name: "@storybook-astro/framework", options: { storyRules: ".storybook/story-rules.ts" } },
  stories: ["../src/**/*.stories.ts"],
});
