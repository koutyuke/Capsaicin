import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import MenuBar from "./menu-bar.astro";

const meta = preview.meta({ component: MenuBar });

export const Idle = meta.story({
  decorators: [() => ({ component: MacScreen, props: { blockSize: "28px" } })],
});

export const Preventing = meta.story({
  decorators: [() => ({ component: MacScreen, props: { blockSize: "28px", preventing: true } })],
});
