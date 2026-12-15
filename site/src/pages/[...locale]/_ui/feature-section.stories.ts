import preview from "../../../../.storybook/preview";
import FeatureSection from "./feature-section.astro";

const meta = preview.meta({ component: FeatureSection, parameters: { layout: "fullscreen" } });

export const Default = meta.story({
  args: {
    id: "feature-title",
    slots: {
      description: "Capsaicin also turns off automatically when your battery runs low.",
    },
    title: { first: "For as long as you need.", second: "Then right back to normal." },
    topic: "Automatic shutoff",
  },
});
