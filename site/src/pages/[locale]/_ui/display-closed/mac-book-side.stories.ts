import preview from "../../../../../.storybook/preview";
import MacBookSide from "./mac-book-side.astro";

const meta = preview.meta({ component: MacBookSide });

export const Open = meta.story({ args: { lid: "open" } });

export const Closed = meta.story({ args: { lid: "closed" } });
