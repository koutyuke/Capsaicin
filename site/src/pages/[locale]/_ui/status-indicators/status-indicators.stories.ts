import preview from "../../../../../.storybook/preview";
import StatusIndicators from "./status-indicators.astro";

const meta = preview.meta({ component: StatusIndicators, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
