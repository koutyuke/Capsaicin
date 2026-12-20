# Capsaicin の Web サイト

`site/` は、Capsaicin を紹介する Web サイトのソースである。Astro で英語と日本語の静的な HTML を生成し、GitHub Pages の `https://koutyuke.github.io/Capsaicin/` で公開する。技術の選定と言語の URL は [`DEC-SYS-035`](../docs/meta/decisions/DEC-SYS-035-website-stack-and-locale-urls.md)、CI と公開は [`DEC-SYS-034`](../docs/meta/decisions/DEC-SYS-034-website-ci-and-pages.md)、ソースの置き方の規約は [`DEC-SYS-036`](../docs/meta/decisions/DEC-SYS-036-website-source-layout.md) にある。

## 開発する

devShell に入り、`site/` で次を実行する。

```sh
pnpm install --frozen-lockfile
pnpm run dev
```

開発サーバーは `http://localhost:4321/` で開き、英語のページ `/en/` へ移る。開発中は `base` を付けないので、URL に公開時の `/Capsaicin/` は入らない。

| コマンド         | 実行すること                                             |
| ---------------- | -------------------------------------------------------- |
| `pnpm run dev`   | 開発サーバーを起動する                                   |
| `pnpm run sb`    | Storybook を `http://localhost:6006/` で起動する         |
| `pnpm run fmt`   | ESLint の自動修正と Prettier の整形をかける              |
| `pnpm run check` | 整形、lint、型、ビルド、アプリとの文言、リンクを検査する |
| `pnpm run build` | 公開用の HTML を `dist/Capsaicin/` に出力する            |

## 全体の構成

```text
site/
├── astro.config.mjs          公開 URL、base、i18n、フォント
├── scripts/                  pnpm run check が使う検査
├── .storybook/               Storybook の設定と、ストーリー用の部品
└── src/
    ├── pages/
    │   ├── index.astro       / を英語のページへ転送する
    │   └── [locale]/
    │       ├── index.astro   言語ごとのホーム
    │       ├── _assets/      ホームの複数の区画で使う LED のシンボル
    │       └── _ui/          ホームの区画（hero/、automatic-shutoff/、display-closed/、status-indicators/、controls/、faq/、closing/）と共通の部品
    ├── layouts/              <html> の骨格、ヘッダー、フッター
    ├── shared/               汎用の部品、共有のアセット、外部リンク、文言の辞書
    └── styles/               リセット、デザイントークン、要素の既定
```

## 言語ごとのページ

`src/shared/i18n/strings.ts` の `locales` に対応する言語を、`defaultLocale` に既定の言語（`en`）を指定する。`astro.config.mjs` の i18n はこの一覧を読み、どの言語の URL にも言語コードを付ける（`prefixDefaultLocale: true`）。

`src/pages/[locale]/index.astro` は、`getStaticPaths` で `locales` から `/en/` と `/ja/` を生成する。ページを足すときは `src/pages/[locale]/{ルート}/index.astro` を作り、同じように `getStaticPaths` を書くと、両方の言語のページができる。コンポーネントは、URL から決まる `Astro.currentLocale` で言語を知る。`src/pages/index.astro` は、`/` に英語のページへすぐに移る転送用の HTML を出す。

画面の文言は `strings(locale)` で引く。言語が未指定か一覧にない場合は、既定の言語の辞書を使う。`astro check` で、`locales` の各言語に辞書があるか、キーが英語の辞書と揃っているかを確かめる。

`scripts/check-app-strings.mjs` では、メニュー、HUD、時間の制限の選択肢、「ディスプレイを閉じたとき」の項目名と選択肢、設定のグループ名「ホットキー」「コマンドライン」を、アプリの次の String Catalog と照合する。

- `Sources/Capsaicin/MenuBar/MenuBar.xcstrings`
- `Sources/Capsaicin/HUD/HUD.xcstrings`
- `Sources/Capsaicin/Settings/SettingsSleep.xcstrings`
- `Sources/Capsaicin/Settings/SettingsControls.xcstrings`

よくある質問の回答が “…” や「…」で引用する項目名は、`Sources/Capsaicin/` のすべての String Catalog のどれかの値と一致することを確かめる。

## ページの組み立て

`SiteLayout`（`src/layouts/site-layout.astro`）が、`<html>`、`<head>`、ヘッダー、フッターを出す。`<head>` には、題名、favicon、`hreflang`、フォントの preload、cascade layers の順序が入る。ページは `SiteLayout` の中に区画を並べる。

最新版へのリンク（`src/shared/config/links.ts` の `latestRelease`）は、ページを開くと `SiteLayout` が GitHub API で最新のリリースを引き、その DMG の URL に差し替える。押すとリリースのページを開かずに DMG を保存する。API を使えないときは、リリースのページを開く。

ページ本体の `<main>` は下端の角を丸めた面で、フッター（`src/layouts/site-footer.astro`）はその裏の黒い面に置く。フッターが画面に入ってくる間は、中身を `view-timeline` で上へずらし、`<main>` が離れるにつれてせり上がって見せる。対応しないブラウザーと、動きを減らす設定では、フッターは普通にスクロールする。

ホームは次の7つの区画でできている。

- `Hero`（`_ui/hero/`）では、製品の説明と、MacBook の画面を CSS で描いたデモを表示する。メニューバー、Capsaicin のメニュー、ウインドウは `_ui/hero/mac/` にある。
- `AutomaticShutoff`（`_ui/automatic-shutoff/`）では、時間の制限を選ぶとデモの終了時刻が変わる。
- `DisplayClosed`（`_ui/display-closed/`）では、横から見た MacBook を SVG で描き、「ディスプレイを閉じたとき」の3つの選択肢を紹介する。
- `StatusIndicators`（`_ui/status-indicators/`）では、Caps Lock の LED が点いたキーボードと、終了時刻を出した HUD を並べる。キーボードは製品画像をもとに SVG で描く。
- `Controls`（`_ui/controls/`）では、メニューバー、ホットキー、コマンドラインからスリープ防止を切り替える方法を3枚のカードで紹介する。
- `Faq`（`_ui/faq/`）では、よくある質問を `<details>` の開閉で並べる。
- `Closing`（`_ui/closing/`）では、`Hero` と対になる見出しとダウンロードのボタンを置く。

`Hero` と `Closing` ではダウンロードのボタン（`_ui/download-button.astro`）を、`Controls` と `Faq` ではコマンドの表示（`_ui/shell-command.astro`）を共有する。

`Hero` と `StatusIndicators` では HUD（`_ui/hud.astro`）を共有し、壁紙（`_ui/wallpaper.module.css`）は `Closing` の背景にも使う。LED のシンボル（`_assets/`）は `Controls` でも使う。

区画は、ルートを `aria-labelledby` で見出しを指す `<section>` にし、見出しを `<h2>` にする。そのほかの要素の並びとレイアウトは区画ごとに決めてよいが、CSS を外しても読み上げの順で意味が通るようにする。

要素に `data-reveal="pending"` を付けると、画面に入ったときに一度だけ、下から浮き上がりながら現れる。同時に画面に入った要素は、文書の順に少しずつ遅れて始まる。JavaScript が動かないときと、動きを減らす設定では、初めから表示する。`Hero` には付けず、開いた直後から読めるようにする。フッターは独自の動きを持つので付けない。

## ブラウザーで動くスクリプト

JavaScript を持つのは次の6つのコンポーネントである。

- `site-layout.astro`: `data-reveal` を付けた要素が画面に入ったときの表示と、最新版へのリンクの DMG の URL への差し替え
- `language-switch.astro`: 選んだ言語のページへの移動と、戻るで復元したときの選択の戻し
- `mac-book.astro`: デモでのスリープの抑止の切り替え、HUD の表示、画面が暗くなって消えるまでの時間
- `duration-timeline.astro`: 選んだ時間の制限に合わせた、終わる時刻の表示
- `mac-book-side.astro`: MacBook の本体が半分以上見えると、閉じたディスプレイが15度まで開く動き
- `segmented-control.astro`: 選んだ項目に合わせた背景の位置

最新版へのリンクは `href` で探し、ほかはどれも `data-*` 属性で目印を付けた要素を `querySelectorAll` で探す。状態は `data-*` 属性と CSS のカスタムプロパティに書き、見た目の変化は CSS が受け持つ。

## スタイル

`src/styles/global.css` が、リセット、デザイントークン、要素の既定を、それぞれ `reset`、`tokens`、`base` の cascade layer に読み込む。デザイントークンは Radix Colors と `src/styles/tokens/` の色、文字、余白、動きである。レイヤーの順序（`reset, tokens, base, components, utilities`）は `SiteLayout` の `<head>` の先頭に書く。バンドルした CSS の中の並びはファイルの置き場所で変わるので、優先順位を先に決めておくためである。

コンポーネントのスタイルは、各 `.astro` の `<style>`（scoped CSS）に `@layer components` で書き、色や余白はトークンのカスタムプロパティで指定する。`--color-surface` は、いま載っている面の色を表す。背景を変える区画がこの値を上書きし、中の要素は面に溶け込む色としてこれを使う。

ホームの区画で共通のスタイルは `_ui/section.module.css` に置く。各区画ではこのファイルを CSS Modules として import し、見出しの上のラベルに `topic`、見出しに `title`、説明文に `description` の各クラスを必要に応じて付ける。

余白や本文の書体、最大幅を指定する `--section-*` は、ルートの `<section>` に `section` クラスを付けた区画の中でだけ使える。区画に固有の値を `global.css` のトークンに入れないためである。よくある質問の回答にも、説明文と同じ `--section-body-font` と `--section-body-max-inline-size` を使う。

`--section-align` は、画面幅に応じた区画の揃え方（広い画面では `center`、`48rem` 未満では `start`）を持つ。切り替える幅はメディアクエリでしか書けないので、このファイルだけに置く。どの要素をこの値に従わせるかは区画が決め、`text-align`、`align-items`、`justify-items` などに渡す。従わせない要素は、区画の中で揃え方を直接書く。

## フォントとアセット

フォントは Astro の fonts API で読み込む。本文は Inter（`--font-inter`）で、日本語は Hiragino Sans などのシステムのフォントで表示する。デモの手書き風の注記に使う Caveat（`--font-hand`）は、両方の言語の注記に使う文字だけを読み込む。Mac のデモの文字は `--font-mac` を使う。

画像は `astro:assets` で変換し、SVG はコンポーネントとして import する。アイコンには Lucide（`@lucide/astro`）、`src/shared/assets/` のブランドのアイコン、SF Symbols のシンボルを使う。ホームの LED のシンボルは `_assets/` に、`Hero` だけで使うシンボルは `_ui/hero/mac/assets/` に置く。

## Storybook

ストーリーは対象のコンポーネントの隣に置く。表示名は `.storybook/main.ts` がファイルのパスから作り、層、ページ、コンポーネントの順に並べる。`ui` と `_ui`、`[locale]` のような動的な段は省き、続けて同じ名前になる段は1つにする。`[locale]` の直下のページは `Home` と呼ぶ。たとえば `src/pages/[locale]/_ui/hero/mac/menu-bar.stories.ts` は `Pages/Home/Hero/Mac/MenuBar` になる。

`.storybook/` には、ほかに次のファイルがある。

- `preview.ts`: `global.css` を読み込む
- `story-rules.ts`: `storybook dev` が読み込まない `astro:i18n` を差し替える
- `mac-screen.astro`: Mac のデモの部品を単独で表示するための画面の枠。文字の指定と、スリープを止めているかの状態（`data-preventing`）を与える

Lucide のアイコンのように moduleId を持たないコンポーネントをストーリーの引数に渡すと、`[object Object]` と表示される。引数には、プロジェクトの SVG のようにファイルから import したものを渡す。`storybook build` は `astro:i18n` のエラー（`i18nNotEnabled`）で失敗するので、Storybook は `pnpm run sb` で手元だけで使う。

## 検査

`pnpm run check` は次の順に実行し、失敗したところで止まる。CI のジョブ「Website checks」も同じコマンドを実行する。

1. Prettier で整形を検査する
2. ESLint で TypeScript、Astro のテンプレート、アクセシビリティ、import の順序を検査する
3. Stylelint で CSS と `.astro` の `<style>` を検査する
4. `astro check` で型を検査する
5. ビルドする
6. アプリの String Catalog と文言を照合する（`check:app-strings`）
7. ビルドした HTML の内部リンク、ページ内のアンカー、CSS の参照を linkinator で確かめる（`check:links`）。外部のリンクは確かめない

`astro check` は、ストーリーが import する `.astro`、`.svg`、`.png` のパスの誤りを見つけない。Astro がこれらをワイルドカードのモジュールとして宣言しているためである。ファイルを動かしたら、Storybook でストーリーが表示されるかを確かめる。
