import MacScreen from "../../../../../../.storybook/mac-screen.astro";
import preview from "../../../../../../.storybook/preview";
import Skeleton from "./skeleton.astro";

const meta = preview.meta({
  component: Skeleton,
  decorators: [() => ({ component: MacScreen, props: { inlineSize: "200px" } })],
});

export const Default = meta.story({
  args: { width: "160px" },
});
