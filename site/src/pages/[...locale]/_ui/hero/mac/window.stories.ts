import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import Window from "./window.astro";

const meta = preview.meta({
  component: Window,
  decorators: [() => ({ component: MacScreen, props: { blockSize: "160px", inlineSize: "400px" } })],
});

export const Inactive = meta.story({
  args: { slots: { titlebar: "<span>Title</span>" } },
});

export const Active = meta.story({
  args: { active: true, slots: { titlebar: "<span>Title</span>" } },
});

export const Toolbar = meta.story({
  args: { active: true, slots: { titlebar: "<span>Title</span>" }, toolbar: true },
});
