import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import Hud from "./hud.astro";

const meta = preview.meta({ component: Hud });

export const Off = meta.story({
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "fit-content" } })],
});

export const On = meta.story({
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "fit-content", preventing: true } })],
});
