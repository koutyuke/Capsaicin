import preview from "../../../../../.storybook/preview";
import Faq from "./faq.astro";

const meta = preview.meta({ component: Faq, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
