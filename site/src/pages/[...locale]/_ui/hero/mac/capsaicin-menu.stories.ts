import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import CapsaicinMenu from "./capsaicin-menu.astro";

const meta = preview.meta({ component: CapsaicinMenu });

export const Idle = meta.story({
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "268px" } })],
});

export const Preventing = meta.story({
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "268px", preventing: true } })],
});
