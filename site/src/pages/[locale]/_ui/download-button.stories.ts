import preview from "../../../../.storybook/preview";
import DownloadButton from "./download-button.astro";

const meta = preview.meta({ component: DownloadButton });

export const Default = meta.story({});
