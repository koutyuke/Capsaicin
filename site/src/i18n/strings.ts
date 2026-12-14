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
    chat: {
      composer: "Ask anything",
      reply: "On it. This will take a while, so I’ll keep going until every test passes.",
      request: "Move the test suite to the new runner and fix whatever breaks. I’ll be away for a bit.",
      running: "Running the full suite… 214 / 356",
      stepFixed: "Fixed 3 flaky tests",
      stepUpdated: "Updated 48 test files",
      title: "Test runner migration",
    },
    clock: "Mon Dec 14  9:41",
    copy: {
      detail: "18.2 GB of 48.6 GB — About 12 minutes",
      message: "Copying “Footage” to “Backup”",
      title: "Copy",
    },
    hint: "Try it!",
    label: "Sleep prevention demo",
    menu: {
      changeTime: "Change Turn-Off Time",
      headerActive: "Sleep Prevention On",
      headerIdle: "Capsaicin",
      noCondition: "Continues until you turn it off",
      quickSettings: "Quick Settings",
      quit: "Quit Capsaicin",
      settings: "Settings…",
      start: "Turn Sleep Prevention On",
      startFor: "Turn On with Time Limit",
      startNoTimeLimit: "Turn On with No Time Limit",
      startSubtitle: "Until turned off",
      stop: "Turn Sleep Prevention Off",
    },
    menuBar: ["File", "Edit", "View", "Go", "Window", "Help"],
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
    chat: {
      composer: "何でも聞いてください",
      reply: "取りかかります。時間がかかるので、すべてのテストが通るまで続けます。",
      request: "テストを新しいランナーに移して、壊れたところを直しておいて。しばらく席を外します。",
      running: "すべてのテストを実行中… 214 / 356",
      stepFixed: "不安定なテストを3件修正",
      stepUpdated: "テストファイルを48件更新",
      title: "テストランナーの移行",
    },
    clock: "12月14日(月) 9:41",
    copy: {
      detail: "48.6 GB 中 18.2 GB — 残り約12分",
      message: "“Footage”を“Backup”にコピー中",
      title: "コピー",
    },
    hint: "試してみて！",
    label: "スリープ防止のデモ",
    menu: {
      changeTime: "オフにする時刻を変更",
      headerActive: "スリープ防止中",
      headerIdle: "Capsaicin",
      noCondition: "手動でオフにするまで継続",
      quickSettings: "クイック設定",
      quit: "Capsaicinを終了",
      settings: "設定…",
      start: "スリープ防止をオンにする",
      startFor: "時間・時刻を指定してオン",
      startNoTimeLimit: "時間指定なしでオン",
      startSubtitle: "オフにするまで",
      stop: "スリープ防止をオフにする",
    },
    menuBar: ["ファイル", "編集", "表示", "移動", "ウインドウ", "ヘルプ"],
    off: "スリープ防止 オフ",
    on: "スリープ防止 オン",
  },
};

export const repository = "https://github.com/koutyuke/Capsaicin";
export const sponsors = "https://github.com/sponsors/koutyuke";

export function strings(locale: string | undefined) {
  return locale === "ja" ? ja : en;
}
