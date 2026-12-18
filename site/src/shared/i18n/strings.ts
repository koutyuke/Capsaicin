const en = {
  title: "Capsaicin | Keep your Mac awake, on your terms.",
  controls: {
    body: "One click in the menu bar. A hotkey that keeps your hands on the keyboard. And with the CLI, you can control it straight from Terminal or build it right into your scripts.",
    cli: "Command Line",
    emphasis: "However you’re working, switch the way that feels most natural.",
    hotkey: { label: "Control-Option-Command-C", title: "Hotkey" },
    menuBar: "Menu Bar",
    title: { first: "With a click, a key,", second: "or a command." },
    topic: "Controls",
  },
  displayClosed: {
    body: {
      after: "You decide what the display does, too. Turn it off, set brightness to 0, or even let it stay on.",
      before: "Go ahead and step away during a long build, a big download, or an AI task.",
      emphasis: "Your MacBook keeps everything running, even while closed.",
    },
    choices: {
      keepOn: { caption: "Screen stays on, brightness unchanged", label: "Stay on" },
      turnOff: { caption: "Screen goes to sleep", label: "Turn display off" },
      zeroBrightness: { caption: "Screen stays on, but dark", label: "Set brightness to 0" },
    },
    setting: "When display is closed",
    title: { first: "Display closed.", second: "Work uninterrupted." },
    topic: "MacBook display",
  },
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
    title: { accent: "Your", after: " terms.", before: "on ", first: "Keep your Mac awake," },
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
  statusIndicators: {
    body: {
      after: "You keep typing as usual. Just a tiny light on the key stays on, letting you know your Mac is awake.",
      before: "The moment you turn it on, a quick HUD shows how long it’ll last.",
      emphasis: "After that, your keyboard’s Caps Lock LED takes over as a quiet reminder.",
    },
    hud: { caption: "Check the end time without opening the menu.", detail: "Until 1:00 PM", title: "HUD. " },
    keyboard: { caption: "See that it’s on, even in full screen.", title: "Caps Lock LED. " },
    title: { first: "First on screen.", second: "Then at your fingertips." },
    topic: "Status indicators",
  },
};

const ja: typeof en = {
  title: "Capsaicin | Macのスリープを、思いのままに。",
  controls: {
    body: "メニューバーからクリックひとつで。ホットキーなら、キーボードから手を離さずに。さらにCLIを使えば、ターミナルからの操作やスクリプトへの組み込みまでこなせます。",
    cli: "コマンドライン",
    emphasis: "そのときの作業に合わせて、いちばん自然な方法で切り替えられます。",
    hotkey: { label: "Control＋Option＋Command＋C", title: "ホットキー" },
    menuBar: "メニューバー",
    title: { first: "マウスでも、キーでも、", second: "コマンドでも。" },
    topic: "スリープ防止の切り替え",
  },
  displayClosed: {
    body: {
      after:
        "閉じたときの画面も自由自在。ディスプレイだけをオフにしたり、明るさを0にしたり、オンのままにすることだって。",
      before: "長いビルドや大容量のダウンロード、AIの作業中に席を離れたくなっても大丈夫。",
      emphasis: "MacBookを閉じたままでも、進行中の処理を途切れさせません。",
    },
    choices: {
      keepOn: { caption: "画面はついたまま、明るさもそのまま", label: "オンのまま" },
      turnOff: { caption: "画面はスリープ", label: "ディスプレイをオフ" },
      zeroBrightness: { caption: "画面はついたまま、真っ暗に", label: "明るさを0" },
    },
    setting: "ディスプレイを閉じたとき",
    title: { first: "画面を閉じても、", second: "作業は止まらない。" },
    topic: "ディスプレイを閉じたとき",
  },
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
    topic: "自動解除",
  },
  statusIndicators: {
    body: {
      after: "入力はいつも通り。キーの小さな光だけが、Macが起きていることを伝え続けます。",
      before: "オンにした瞬間は、いつまで続くかをHUDが画面に表示。",
      emphasis: "そのあとは、キーボードのCaps Lock LEDが静かな目印になります。",
    },
    hud: { caption: "メニューを開かずに、終了時刻を確認できます。", detail: "13:00まで", title: "HUD。" },
    keyboard: { caption: "フルスクリーン表示でも、オンになっていることがわかります。", title: "Caps Lock LED。" },
    title: { first: "切り替えは画面に。", second: "そのあとは指先に。" },
    topic: "スリープ防止の状態",
  },
};

// 先頭が既定の言語。
export const locales = ["en", "ja"] as const;

export const repository = "https://github.com/koutyuke/Capsaicin";
export const sponsors = "https://github.com/sponsors/koutyuke";

export function strings(locale: string | undefined) {
  return locale === "ja" ? ja : en;
}
