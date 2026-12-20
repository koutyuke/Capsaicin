import MacScreen from "../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../.storybook/preview";
import Keyboard from "./keyboard.astro";

const meta = preview.meta({ component: Keyboard });

export const Default = meta.story({
  decorators: [() => ({ component: MacScreen, props: { blockSize: "16rem", inlineSize: "24rem" } })],
});
