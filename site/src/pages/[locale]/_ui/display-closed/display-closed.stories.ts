import preview from "../../../../../.storybook/preview";
import DisplayClosed from "./display-closed.astro";

const meta = preview.meta({ component: DisplayClosed, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
