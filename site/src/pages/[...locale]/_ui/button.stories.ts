import AppleIcon from "../_assets/apple.svg";
import preview from "../../../../.storybook/preview";
import Button from "./button.astro";

const meta = preview.meta({
  component: Button,
  args: { href: "https://github.com/koutyuke/Capsaicin/releases/latest" },
});

const label = "Download for Mac";
const icon = { component: AppleIcon, props: { "aria-hidden": "true", height: 22, width: 22 } };

export const Solid = meta.story({
  args: { slots: { default: label }, variant: "solid" },
});

export const SolidWithIcon = meta.story({
  args: { slots: { default: label, icon }, variant: "solid" },
});

export const Outline = meta.story({
  args: { slots: { default: label }, variant: "outline" },
});

export const OutlineWithIcon = meta.story({
  args: { slots: { default: label, icon }, variant: "outline" },
});
