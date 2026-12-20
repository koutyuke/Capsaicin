import preview from "../../.storybook/preview";
import SiteFooter from "./site-footer.astro";

const meta = preview.meta({ component: SiteFooter, parameters: { layout: "fullscreen" } });

export const Default = meta.story({ args: { page: "" } });
