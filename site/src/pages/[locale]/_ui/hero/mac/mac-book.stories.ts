import preview from "../../../../../../.storybook/preview";
import MacBook from "./mac-book.astro";

const meta = preview.meta({ component: MacBook });

export const Default = meta.story({});
