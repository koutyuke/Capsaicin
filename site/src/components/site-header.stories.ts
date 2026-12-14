import preview from "../../.storybook/preview";
import SiteHeader from "./site-header.astro";

const meta = preview.meta({ component: SiteHeader, parameters: { layout: "fullscreen" } });

export const Default = meta.story({ args: { page: "" } });
