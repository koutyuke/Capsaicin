import MacScreen from "../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../.storybook/preview";
import { strings } from "../../../../shared/i18n/strings";
import Desktop from "./desktop.astro";

const meta = preview.meta({ component: Desktop, args: { detail: strings("en").statusIndicators.hud.detail } });

export const Default = meta.story({
  decorators: [() => ({ component: MacScreen, props: { blockSize: "16rem", inlineSize: "24rem", preventing: true } })],
});
