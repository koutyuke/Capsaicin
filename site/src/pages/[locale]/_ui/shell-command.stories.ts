import preview from "../../../../.storybook/preview";
import ShellCommand from "./shell-command.astro";

const meta = preview.meta({ component: ShellCommand });

export const Default = meta.story({ args: { command: "capsaicin on --for 1h" } });
