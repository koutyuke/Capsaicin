---
schema: task
id: TASK-132
title: Web サイトの土台を site/ に作り、CI と GitHub Pages の公開を組む
status: in_progress
requirements: []
depends_on: []
assignee: Codex（gpt-6.3-astra）
---

# TASK-132 Web サイトの土台を site/ に作り、CI と GitHub Pages の公開を組む

## 目的

`DEC-SYS-033` と `DEC-SYS-034` のとおりに、Web サイトの開発環境、検査、CI、公開のワークフローを作る。ページの構成とデザインは後の作業で決めるので、ここでは土台が正しく動くことを示す最小のページだけを置く。

## 範囲

触ってよいもの:

- `site/` の下すべて（新規）
- `flake.nix`（devShell に `nodejs_24` と `pnpm` を足す）。`flake.lock` は更新しない
- `treefmt.nix` と `.markdownlint-cli2.jsonc`（`site/**` を対象から外す）
- `justfile` の `lint-build-tools`
- `.github/build-tools.env`（`NODE_VERSION` を足す）
- `.github/workflows/ci.yml`、`.github/workflows/pages.yml`（新規）
- `.github/actions/` の下に、Node.js と pnpm を入れる composite action を1つ足してよい
- `AGENTS.md`（開発環境の表、置き場所、検証の節）

触ってはいけないもの: `Sources/`、`Packages/`、`Tests/`、`project.yml`、`docs/`（このチケットを除く）、ほかのワークフロー。リポジトリの設定（GitHub Pages の有効化を含む）、`git commit`、`git push`。

## 作るもの

### サイト

- Astro の静的出力。`site: "https://koutyuke.github.io"`、`base: "/Capsaicin"`。
- i18n は英語を `/`、日本語を `/ja/`（既定の言語に接頭辞を付けない）。ページ内のリンクは `base` と言語を考慮した URL にする（`astro:i18n` の関数などを使い、パスを手で組み立てない）。
- ページは英語と日本語のトップページ1枚ずつ。内容は README の製品名、1文の説明、最新のリリースへのリンク（`https://github.com/koutyuke/Capsaicin/releases/latest`）、リポジトリへのリンク、言語の切り替えリンクだけにする。`<html lang>`、`<title>`、`hreflang` の `<link rel="alternate">` を言語ごとに正しく出す。
- 共通の `Layout.astro`、言語の切り替え、リンクのボタンをコンポーネントにする。Lucide のアイコンを少なくとも1か所で使う（Astro 用の公式パッケージを使う）。
- 色は Radix Colors（`@radix-ui/colors`）の CSS を読み、意味の名前を持つカスタムプロパティ（背景、文字、アクセントなど）に割り当てて使う。ライトとダークの両方を `prefers-color-scheme` で切り替える。
- Storybook と `@storybook-astro/framework` を入れ、上のコンポーネントのうち1つ以上の story を置く。`pnpm run storybook` で起動する。CI では実行しない。

### 検査

- `tsconfig.json` は `astro/tsconfigs/base` と `@tsconfig/strictest` を重ねる。
- ESLint（flat config）、`typescript-eslint`、`eslint-plugin-astro` の recommended、`eslint-plugin-astro` の `jsx-a11y-recommended`（`eslint-plugin-jsx-a11y-x` を入れる）。import の順序とまとめ方は [nekomimi-maid-ramen](https://github.com/koutyuke/nekomimi-maid-ramen) の設定を読み、同じまとめ方を ESLint のルール1つで検査・自動修正できるようにする。
- Stylelint と `postcss-html` で、`*.css` と `.astro` の `<style>` を検査する。
- Prettier と `prettier-plugin-astro`。行幅 120。そのほかの規約は nekomimi-maid-ramen にそろえる。
- 内部リンクと画像の参照切れの検査。ビルドした HTML を公開先と同じ `/Capsaicin/` の配下で確かめる。保守されている既存のツールを優先し、自作するなら小さく保ってテストを付ける。
- `site/package.json` のスクリプトは、少なくとも `dev`、`build`、`preview`、`fmt`、`check`、`storybook` を持つ。`check` は CI と同じ検査（整形の差分、lint、Stylelint、`astro check`、ビルド、参照切れ）を順に実行し、ファイルを書き換えない。
- `packageManager` に devShell の pnpm と同じ版（`nix develop --command pnpm --version`）を書く。`pnpm-lock.yaml` をコミットできる状態で置く。
- `node_modules`、ビルドの出力、Astro のキャッシュは Git に入れない（`site/.gitignore`）。

### 版の照合

- `.github/build-tools.env` に `NODE_VERSION` を足す（devShell の Node.js の版と同じ値）。
- `just lint-build-tools` で、devShell の `node --version` が `NODE_VERSION` と、`pnpm --version` が `site/package.json` の `packageManager` の版と一致することを確かめる。食い違ったら、既存の行と同じ形の英語のメッセージで失敗する。

### CI と公開

- `ci.yml` に Ubuntu のジョブ「Website checks」を足し、「All checks passed」の `needs` に加える。条件を付けず常に実行する。Node.js は `.github/build-tools.env` の版、pnpm は `packageManager` の版を入れ、`pnpm install --frozen-lockfile` の後に `pnpm run check` を実行する。
- `pages.yml` は `workflow_dispatch` だけで動き、`develop` 以外からの実行では公開しない。CI と同じ検査を通ったビルドだけを `actions/upload-pages-artifact` と `actions/deploy-pages` で公開する。環境は `github-pages`。公開が重ならないよう `concurrency` を設定する。
- 外部の Action はコミットの SHA で固定し、版をコメントで添える（既存のワークフローと同じ形）。権限は要るジョブにだけ与える。
- Node.js と pnpm を入れる手順を CI と公開で二重に書かない。

### 文書

- `AGENTS.md` の開発環境の表に Node.js と pnpm を足し、`site/` の置き場所と、サイトの検証のコマンド（`site/` での `pnpm run check`）を書く。ルートの treefmt と markdownlint が `site/` を見ないことも書く。

## 完了条件

- リポジトリのルートで `nix develop --command just check` が通る。
- `nix develop --command bash -c 'cd site && pnpm install --frozen-lockfile && pnpm run check'` が通る。
- ビルドした `/` と `/ja/` の HTML で、`lang`、`title`、`hreflang`、リンクの URL が `/Capsaicin/` を含む正しい値になっている。
- 参照切れの検査が、壊した内部リンクと壊した画像の参照をそれぞれ検出して失敗する（一時的に壊して確かめ、元に戻す）。
- ESLint がテンプレートのアクセシビリティ違反（例: `alt` のない `<img>`）を、Stylelint が `<style>` の違反を検出する（一時的に壊して確かめ、元に戻す）。
- Storybook が起動し、story が描画される。
- `just lint-build-tools` が、`NODE_VERSION` か `packageManager` をずらすと失敗する（一時的にずらして確かめ、元に戻す）。

## 検証

上の完了条件のコマンドを実行し、結果を報告する。一時的に壊して確かめたものは、壊し方と出た失敗の要点を報告に書く。ワークフローは実行できないので、YAML の構文と、参照する Action の SHA が実在する版のものかを確かめて報告する。

## レビュー
