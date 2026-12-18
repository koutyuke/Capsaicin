import preview from "../../../../../.storybook/preview";
import Controls from "./controls.astro";

const meta = preview.meta({ component: Controls, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
