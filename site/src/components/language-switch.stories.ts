import preview from "../../.storybook/preview";
import LanguageSwitch from "./language-switch.astro";

const meta = preview.meta({ component: LanguageSwitch });

export const Default = meta.story({ args: { page: "" } });
