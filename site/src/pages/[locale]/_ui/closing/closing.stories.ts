import preview from "../../../../../.storybook/preview";
import Closing from "./closing.astro";

const meta = preview.meta({ component: Closing, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
