import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import ChatWindow from "./chat-window.astro";

const meta = preview.meta({ component: ChatWindow });

export const Default = meta.story({
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "360px" } })],
});
