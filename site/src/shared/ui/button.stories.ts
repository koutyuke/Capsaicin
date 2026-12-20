import preview from "../../../.storybook/preview";
import AppleIcon from "../assets/apple.svg";
import Button from "./button.astro";

const meta = preview.meta({
  component: Button,
  args: { href: "https://github.com/koutyuke/Capsaicin/releases/latest" },
});

const label = "Download for Mac";
const icon = { component: AppleIcon, props: { "aria-hidden": "true", height: 22, width: 22 } };

export const Default = meta.story({
  args: { slots: { default: label } },
});

export const WithIcon = meta.story({
  args: { slots: { default: label, icon } },
});
