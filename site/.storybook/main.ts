import { defineMain } from "@storybook-astro/framework/node";

export default defineMain({
  framework: "@storybook-astro/framework",
  stories: ["../src/**/*.stories.ts"],
});
