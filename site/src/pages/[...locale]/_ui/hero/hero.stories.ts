import preview from "../../../../../.storybook/preview";
import Hero from "./hero.astro";

const meta = preview.meta({ component: Hero, parameters: { layout: "fullscreen" } });

export const Default = meta.story({});
