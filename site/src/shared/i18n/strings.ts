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
    lead: "Control idle sleep, display sleep, and what happens when you close your MacBook. Sleep control built for Mac—so it stays awake only when you need it.",
    requirements: "Apple silicon · macOS 26 or later",
    source: "Open source (MIT)",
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
  shutoff: {
    body: "Set a timer for just an hour, keep it on until 1:00 p.m., or go with no time limit until you switch it off. Capsaicin can even turn off automatically when your battery runs low.",
    choices: { hour: "1 hour", manual: "No Time Limit", until: "Until 1:00 PM" },
    emphasis: "When time’s up, it switches off on its own, and your Mac goes right back to its original settings.",
    event: { off: "off", on: "on", subject: "Sleep prevention " },
    legend: "Time limit preview",
    title: { first: "As long as you need.", second: "Then back to normal." },
    topic: "Automatic shutoff",
  },
};

const ja: typeof en = {
  title: "Capsaicin | Macのスリープを、思いのままに。",
  header: {
    download: "ダウンロード",
    getNow: "Get Now",
    home: "Capsaicin ホーム",
    sponsor: "スポンサー",
  },
  hero: {
    allDownloads: "すべてのバージョン",
    download: "Mac版をダウンロード",
    lead: "アイドル状態や、ディスプレイの自動オフ、MacBookを閉じたときのスリープを自由自在に。必要なときだけ起こしておける、Macのためのスリープ管理アプリです。",
    requirements: "Appleシリコン · macOS 26以降",
    source: "オープンソース（MIT）",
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
  shutoff: {
    body: "「1時間だけ」のタイマーも、「13時まで」の時刻指定も、オフにするまでの「時間指定なし」も。バッテリー残量が減ったときの自動解除にも対応しています。",
    choices: { hour: "1時間", manual: "時間指定なし", until: "13:00まで" },
    emphasis: "時間になるとスリープ防止は自動でオフになり、元の設定へすっと戻ります。",
    event: { off: "オフ", on: "オン", subject: "スリープ防止 " },
    legend: "時間指定の表示例",
    title: { first: "必要な間だけ。", second: "終われば元どおり。" },
    topic: "スリープ防止の自動解除",
  },
};

// 先頭が既定の言語。
export const locales = ["en", "ja"] as const;

export const repository = "https://github.com/koutyuke/Capsaicin";
export const sponsors = "https://github.com/sponsors/koutyuke";

export function strings(locale: string | undefined) {
  return locale === "ja" ? ja : en;
}
