import preview from "../../../../../.storybook/preview";
import AutomaticShutoff from "./automatic-shutoff.astro";

const meta = preview.meta({ component: AutomaticShutoff, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
