const en = {
  tagline: "Keep your Mac awake, on your terms.",
  closing: { title: { first: "A spicy kick to keep", second: "your Mac awake." } },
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
  faq: {
    items: [
      {
        answer:
          "Yes. Capsaicin is free and open source under the MIT License, and its source code is available on GitHub.",
        question: "Is Capsaicin free?",
      },
      {
        answer: "Yes. Run this command in Terminal. It also installs the capsaicin command.",
        command: "brew install --cask koutyuke/tap/capsaicin",
        question: "Can I install Capsaicin with Homebrew?",
      },
      {
        answer:
          "Install the helper from “Helper” in Settings, then set “When display is closed” to any option other than “Put Mac to sleep (default)”. While sleep prevention is on, your MacBook stays awake even when you close it. Installing the helper requires an administrator account.",
        question: "How do I keep my MacBook awake with the display closed?",
      },
      {
        answer:
          "Sleep when the display is closed can only be stopped through a system-wide setting, and changing it requires administrator privileges. The helper does just one thing: it turns that setting on and off when Capsaicin asks. Regular sleep prevention works without it, and you can remove the helper anytime from “Helper” in Settings.",
        question: "Why does the helper need administrator privileges?",
      },
      {
        answer:
          "Yes. Turn on “Allow display to turn off automatically” in the menu’s “Quick Settings” or in “Sleep” in Settings. The display then turns off as usual, while your Mac keeps running.",
        question: "Can the display turn off while my Mac stays awake?",
      },
      {
        answer:
          "By default, sleep prevention turns off automatically when your battery drops below 20% and your Mac isn’t connected to a power adapter. You can change the level in “Sleep” in Settings.",
        question: "Will Capsaicin drain my battery?",
      },
      {
        answer:
          "Not at the same time. Their sleep settings can conflict with Capsaicin’s, so sleep may not be prevented or restored as expected. Quit the other app completely before opening Capsaicin.",
        question: "Can I use Capsaicin alongside other keep-awake apps?",
      },
      {
        answer:
          "Make sure “Light up Caps Lock LED while preventing sleep” is on in “Feedback” in Settings. If it is, a key remapping app such as Karabiner-Elements may be controlling the LED. Turn off Caps Lock LED control in that app’s settings.",
        question: "Why doesn’t the Caps Lock LED light up?",
      },
    ],
    title: "Questions? Answers.",
    topic: "Support",
  },
  header: {
    download: "Download",
    getNow: "Get Now",
    home: "Capsaicin home",
    sponsor: "Sponsor",
  },
  download: {
    all: "All downloads",
    button: "Download for Mac",
    requirements: "Apple silicon · macOS 26 or later",
  },
  footer: {
    download: "Download",
    issue: "Report an issue",
    latest: "Latest version",
    project: "Project",
  },
  hero: {
    lead: "Control idle sleep, display sleep, and what happens when you close your MacBook. Sleep control built for Mac—so it stays awake only when you need it.",
    source: "Open source (MIT)",
    title: { accent: "Your", after: " terms.", before: "on ", first: "Keep your Mac awake," },
  },
  language: "Language",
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
  sponsor: "Sponsor",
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
  tagline: "Macのスリープを、思いのままに。",
  closing: { title: { first: "Macに、", second: "眠れない刺激を。" } },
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
  faq: {
    items: [
      {
        answer:
          "もちろん、すべての機能を無料で使えます。MITライセンスのオープンソースで、ソースコードもGitHubで公開しています。",
        question: "無料で使える？",
      },
      {
        answer:
          "はい、ターミナルで次のコマンドを実行するだけです。アプリ本体と一緒に、CLIのcapsaicinコマンドも入ります。",
        command: "brew install --cask koutyuke/tap/capsaicin",
        question: "Homebrewでもインストールできる？",
      },
      {
        answer:
          "まず設定の「ヘルパー」を開いて、管理者のアカウントで有効にします。あとは「ディスプレイを閉じたとき」で「Macをスリープ（標準）」以外を選ぶだけ。スリープ防止をオンにしておけば、画面を閉じてもMacBookはそのまま動き続けます。",
        question: "MacBookを閉じたまま動かすには？",
      },
      {
        answer:
          "MacBookを閉じたときのスリープはmacOS全体の設定に関わるため、切り替えるには管理者権限が必要です。ヘルパーはこの設定のオン・オフだけを受け持つ小さなプログラムで、それ以外の操作は一切しません。普段のスリープ防止ならヘルパーなしでも使えますし、設定の「ヘルパー」からいつでも削除できます。",
        question: "なぜヘルパーに管理者権限が必要なの？",
      },
      {
        answer:
          "もちろんです。メニューの「クイック設定」または設定の「スリープ」にある「ディスプレイの自動オフを許可」をオンにしてください。画面はいつも通り自動で消えて、Mac本体はスリープせずに動き続けます。",
        question: "Macは動かしたまま、画面だけオフにできる？",
      },
      {
        answer:
          "心配いりません。初期設定では、電源につながっていない状態でバッテリーが20%を下回ると、スリープ防止が自動でオフになります。この残量の目安は、設定の「スリープ」からいつでも変えられます。",
        question: "うっかりバッテリーを使い切らない？",
      },
      {
        answer:
          "併用はおすすめしません。スリープの制御がぶつかって、うまく効かなかったり、オフにしても元の状態に戻らなくなったりすることがあります。ほかのアプリは完全に終了してからCapsaicinを開いてください。",
        question: "ほかのスリープ防止アプリと一緒に使える？",
      },
      {
        answer:
          "まずは設定の「フィードバック」で、「スリープ防止中にCaps LockのLEDを点灯」がオンになっているか確認してみてください。オンでも光らないときは、Karabiner-Elementsなどキー配列を変えるアプリが干渉していることがあります。そのアプリの設定で、Caps Lock LEDの制御をオフにしてください。",
        question: "Caps LockのLEDが光らないときは？",
      },
    ],
    title: "質問にお答えします。",
    topic: "サポート",
  },
  header: {
    download: "ダウンロード",
    getNow: "Get Now",
    home: "Capsaicin ホーム",
    sponsor: "スポンサー",
  },
  download: {
    all: "すべてのバージョン",
    button: "Mac版をダウンロード",
    requirements: "Appleシリコン · macOS 26以降",
  },
  footer: {
    download: "ダウンロード",
    issue: "不具合を報告",
    latest: "最新版",
    project: "プロジェクト",
  },
  hero: {
    lead: "アイドル状態や、ディスプレイの自動オフ、MacBookを閉じたときのスリープを自由自在に。必要なときだけ起こしておける、Macのためのスリープ管理アプリです。",
    source: "オープンソース（MIT）",
    title: { accent: "思い", after: "のままに。", before: "", first: "Macのスリープを、" },
  },
  language: "言語",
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
  sponsor: "支援する",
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
