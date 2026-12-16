---
schema: decision
id: DEC-SYS-033
title: Web サイトを site/ の Astro で静的に作り、Node.js と pnpm で開発する
status: superseded
supersedes: []
superseded_by: ["DEC-SYS-035"]
requirements: []
based_on: []
---

# DEC-SYS-033 Web サイトを site/ の Astro で静的に作り、Node.js と pnpm で開発する

## 結論

製品の Web サイトを `site/` に置き、Astro で静的な HTML を生成する。アプリの Swift のコードとは依存を共有しない。

### 構成

| 領域 | 採用するもの |
| --- | --- |
| フレームワーク | Astro（静的出力）、TypeScript |
| UI | Astro のコンポーネント。UI ライブラリは使わない |
| CSS | 通常の CSS と、コンポーネントごとの scoped CSS |
| 色 | Radix Colors を CSS のカスタムプロパティとして使う |
| アイコン | Lucide |
| 動き | CSS と Web Animations API |
| 言語 | 英語を `/`、日本語を `/ja/` に置き、Astro の i18n ルーティングで言語ごとに HTML を生成する。ブラウザーの言語による転送はせず、言語の切り替えリンクと `hreflang` を置く |
| コンポーネントカタログ | Storybook と `@storybook-astro/framework`。手元の開発だけで使い、CI でのビルドと公開はしない |

### 開発環境と検査

| 領域 | 採用するもの |
| --- | --- |
| ランタイムとパッケージ管理 | Node.js 24 と pnpm。どちらも Nix の devShell が供給する |
| TypeScript の設定 | `astro/tsconfigs/base` と `@tsconfig/strictest` を重ねる |
| 型検査 | `astro check` |
| lint | ESLint、`typescript-eslint`、`eslint-plugin-astro`。Astro のフロントマター、テンプレート、`<script>` を検査する |
| アクセシビリティ | `eslint-plugin-astro` の `jsx-a11y-recommended` を `eslint-plugin-jsx-a11y-x` で動かす |
| CSS の lint | Stylelint と `postcss-html`。単体の CSS と Astro の `<style>` を検査する |
| 整形 | Prettier と `prettier-plugin-astro`。行幅は 120 にする |
| import の順序 | ESLint で検査し、自動で直せるようにする |

- 型の厳しさ、整形の規約、import のまとめ方は [nekomimi-maid-ramen](https://github.com/koutyuke/nekomimi-maid-ramen) にそろえる。ツールは Astro を扱えるものを選ぶ。
- 版の正は、Node.js が `flake.lock`、pnpm が `site/package.json` の `packageManager` である。CI の Node.js は `.github/build-tools.env` に書き、`just lint-build-tools` で devShell の版と照合する。
- 開発と検査のコマンドは `site/package.json` のスクリプトにまとめ、`site/` の中で `pnpm` から実行する。devShell の外でも、同じ版の Node.js と pnpm があれば同じコマンドで作業できる。
- ルートの treefmt と markdownlint は `site/` を対象から外す。`site/` はサイトの Prettier、ESLint、Stylelint だけで検査する。

## 背景

Capsaicin の紹介、導入の手順、使い方を載せる複数ページのサイトが要る。公開先は GitHub Pages である（`DEC-SYS-034`）。ページの大半は静的な文章で、JavaScript が要るのは製品の動きを見せるデモに限られる。アプリと README は英語と日本語の両方を持つ。

## 選択肢

- Next.js、SvelteKit、Vite と React。静的なページが中心のサイトでは、Astro より構成が重いか、複数ページの扱いが弱い（不採用）。
- UI ライブラリ（shadcn/ui、Radix UI、Material UI、DaisyUI）。汎用の操作画面が少なく、独自の見た目とデモが中心なので、導入の利点が小さい（不採用）。
- Tailwind CSS。デモの筐体や LED の表現のように個別に調整するスタイルが多く、CSS としてまとまっている方が読みやすい（不採用）。
- Bun。`@storybook-astro/framework` が動作要件に Node.js を挙げており、Bun だけで動くかを確かめられない（不採用）。
- Oxlint と ESLint を併用する。Oxlint は Astro のスクリプト部分しか読まず、テンプレートの検査に ESLint が要る。lint のツールが二段になる（不採用）。
- Biome。Astro への対応が実験段階で、言語をまたぐ参照で誤検知がありうる（不採用）。
- Oxfmt。`.astro` の整形は同梱の Prettier に任せるので、Prettier を直接使う方が出力を予測しやすい（不採用）。
- `eslint-plugin-jsx-a11y`。最新版の peer が ESLint 9 までで、ESLint 10 を要求する `eslint-plugin-astro` の最新版と組めない（不採用）。
- 英語だけで始める。日本語を後から足すときに URL とディレクトリの構成を組み替えることになる（不採用）。

## 理由

- Astro はビルド時にコンポーネントを HTML にし、デモのような必要な部分にだけ JavaScript を持たせられる。
- ESLint と `eslint-plugin-astro` なら、1つの lint のツールでテンプレートまで検査できる。
- 版の正を1か所ずつにし、CI と devShell の食い違いを `just lint-build-tools` で検出する。既存の just と XcodeGen と同じ仕組みである（`DEC-SYS-015`）。
- 言語ごとに HTML を生成すると、ページの題名、検索結果、共有したリンクの言語が URL で決まる。

## 影響

- devShell に Node.js と pnpm が加わり、`.github/build-tools.env` に Node.js の版が加わる。
- `eslint-plugin-jsx-a11y-x` は 0.x 系で、メンテナーが1名である。更新が止まる危険を引き受ける。
- Storybook の依存と、その更新の手間が加わる。
- 英語と日本語の原稿を両方保守する。

## 覆す条件

- `eslint-plugin-jsx-a11y` が ESLint 10 に対応したら、本家に戻すかを見直す。
- `eslint-plugin-jsx-a11y-x` の更新が止まり、ESLint や Astro の版上げを妨げたら、アクセシビリティの検査を見直す。
- `@storybook-astro/framework` が Astro の版上げを妨げたら、Storybook を外すかを見直す。
- Biome の Astro 対応が安定したら、lint と整形の構成を見直す。
