# Capsaicin の Web サイト

Capsaicin の紹介サイト。Astro で英語（`/en/`）と日本語（`/ja/`）の静的な HTML を生成し、[GitHub Pages](https://koutyuke.github.io/Capsaicin/) で公開する。

## 開発

Node.js と pnpm は Nix の devShell（`nix develop`）に含まれる。同じ版が入っていれば devShell の外でも使える。

```sh
cd site
pnpm install --frozen-lockfile
pnpm run dev
```

開発時は公開用のベースパス（`/Capsaicin/`）を付けず、`/` から `/en/` へ転送する。

| コマンド         | 内容                                                             |
| ---------------- | ---------------------------------------------------------------- |
| `pnpm run dev`   | 開発サーバーを起動する（`http://localhost:4321/`）               |
| `pnpm run sb`    | Storybook を起動する（`http://localhost:6006/`、手元の開発専用） |
| `pnpm run fmt`   | ESLint の自動修正と Prettier による整形を実行する                |
| `pnpm run check` | 整形、lint、型、ビルド、アプリとの文言照合、内部リンクを検査する |
| `pnpm run build` | 公開用の静的ファイルを `dist/Capsaicin/` に出力する              |

ルートの `just fmt` と `just check` は `site/` を対象外としているため、整形と検査は `site/` で実行する。

## ディレクトリ構成

```text
site/
├── .storybook/   Storybook の設定
├── scripts/      アプリとの文言照合・リンク検査のスクリプト
└── src/
    ├── layouts/  ページ共通のレイアウト、ヘッダー、フッター
    ├── pages/    ルーティング（/ と [locale]/）およびページ専用の実装
    ├── shared/   共通の UI、アセット、設定、文言の辞書
    └── styles/   リセット、デザイントークン、既定スタイル
```

`src/` の層の分け方やページ専用実装（`_ui/`、`_assets/` など）の配置規約は [`DEC-SYS-036`](../docs/meta/decisions/DEC-SYS-036-website-source-layout.md) を参照する。

対応言語と画面の文言は `src/shared/i18n/strings.ts` で管理し、アプリと共通の項目名や引用文言は `pnpm run check` で `Sources/Capsaicin/` の String Catalog と照合する。

## 公開

PR ごとに CI の「Website checks」で `pnpm run check` を実行する。`develop` への push に `site/` 配下の変更が含まれると、[「Pages」ワークフロー](../.github/workflows/pages.yml)で同じ検査を行い、成功したら GitHub Pages に自動で公開する。

初回のマージ前に、リポジトリの「Settings」→「Pages」で「Source」を「GitHub Actions」に設定する。再公開するときは「Pages」ワークフローを `develop` から手動で実行する。

## 関連ドキュメント

- [`DEC-SYS-037`](../docs/meta/decisions/DEC-SYS-037-automatic-website-deployment.md): CI での検査と GitHub Pages への公開方針
- [`DEC-SYS-035`](../docs/meta/decisions/DEC-SYS-035-website-stack-and-locale-urls.md): 技術スタック、開発ツール、言語ごとの URL
- [`DEC-SYS-036`](../docs/meta/decisions/DEC-SYS-036-website-source-layout.md): `src/` の層構成、コロケーション、命名・import の規約
