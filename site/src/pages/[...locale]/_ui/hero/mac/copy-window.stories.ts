import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import CopyWindow from "./copy-window.astro";

const meta = preview.meta({ component: CopyWindow });

export const Default = meta.story({
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "280px" } })],
});
