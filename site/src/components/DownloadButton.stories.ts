import preview from "../../.storybook/preview";
import DownloadButton from "./DownloadButton.astro";

const meta = preview.meta({ component: DownloadButton });

export const LatestRelease = meta.story({
  args: { href: "https://github.com/koutyuke/Capsaicin/releases/latest", label: "Latest release" },
});
