const en = {
  title: "Capsaicin | Keep your Mac awake, on your terms.",
  header: {
    download: "Download",
    getNow: "Get Now",
    home: "Capsaicin home",
    sponsor: "Sponsor",
  },
  hero: {
    allDownloads: "All downloads",
    download: "Download for Mac",
    lead: "Choose which sleep to stop, decide when it ends, and always know it’s on. Control idle sleep, display sleep, and what happens when you close your MacBook. Sleep control built for Mac—so it stays awake only when you need it.",
    requirements: "Apple silicon · macOS 26 or later",
    source: "This project is open source (MIT)",
    sponsor: "Sponsor",
    title: { accent: "your", after: " terms.", before: "on ", first: "Keep your Mac awake," },
  },
  mac: {
    hint: "Try it!",
    label: "Sleep prevention demo",
    menu: {
      headerActive: "Sleep Prevention On",
      headerIdle: "Capsaicin",
      start: "Turn Sleep Prevention On",
      startSubtitle: "Until turned off",
      stop: "Turn Sleep Prevention Off",
    },
    off: "Sleep prevention off",
    on: "Sleep prevention on",
  },
};

const ja: typeof en = {
  title: "Capsaicin | Macのスリープを、思いのままに。",
  header: {
    download: "ダウンロード",
    getNow: "入手",
    home: "Capsaicin ホーム",
    sponsor: "スポンサー",
  },
  hero: {
    allDownloads: "すべてのバージョン",
    download: "Mac版をダウンロード",
    lead: "止めるスリープを選び、終わる時刻を決め、オンになっていることがいつでも分かる。アイドル状態のスリープ、ディスプレイの自動オフ、MacBookを閉じたときの動きまで自在に。必要なときだけ起こしておける、Macのためのスリープ管理アプリです。",
    requirements: "Appleシリコン · macOS 26以降",
    source: "オープンソース（MITライセンス）",
    sponsor: "支援する",
    title: { accent: "思い", after: "のままに。", before: "", first: "Macのスリープを、" },
  },
  mac: {
    hint: "Try it!",
    label: "スリープ防止のデモ",
    menu: {
      headerActive: "スリープ防止中",
      headerIdle: "Capsaicin",
      start: "スリープ防止をオンにする",
      startSubtitle: "オフにするまで",
      stop: "スリープ防止をオフにする",
    },
    off: "スリープ防止 オフ",
    on: "スリープ防止 オン",
  },
};

export const repository = "https://github.com/koutyuke/Capsaicin";
export const sponsors = "https://github.com/sponsors/koutyuke";

export function strings(locale: string | undefined) {
  return locale === "ja" ? ja : en;
}
