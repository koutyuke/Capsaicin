import preview from "../../../../.storybook/preview";
import SegmentedControl from "./segmented-control.astro";

const meta = preview.meta({ component: SegmentedControl });

export const Default = meta.story({
  args: {
    name: "duration",
    options: [
      { label: "1 hour", value: "hour" },
      { label: "Until 1:00 PM", value: "until" },
      { label: "No Time Limit", value: "manual" },
    ],
    value: "hour",
  },
});
