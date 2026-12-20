---
schema: task
id: TASK-133
title: develop にサイトの変更を取り込んだら GitHub Pages に自動公開する
status: in_review
requirements: []
depends_on: []
assignee: Codex（GPT-6.3 Astra）
---

# TASK-133 develop にサイトの変更を取り込んだら GitHub Pages に自動公開する

## 目的

サイトの変更をマージした後、手動で公開する手間を省く。

## 範囲

- `.github/workflows/pages.yml`、`.github/build-tools.env` の参照コメント
- `site/README.md` の公開手順と参照先
- `DEC-SYS-034` の置き換え、`DEC-SYS-037`、このチケット

## 完了条件

`develop` への push に `site/` 配下の変更が含まれるときだけ自動で公開する。`develop` からの手動実行も残す。どちらもサイトの検査に通った成果物だけを公開する。

## 検証

ワークフローの起動条件、ブランチの制限、ジョブの依存関係を確認する。`just check` と `site/` の `pnpm run check` を実行する。

## レビュー

変更前の起動条件は手動実行のみだった。変更後は `push` に `develop` と `site/**` の両方を指定し、手動実行と `develop` の制限を維持した。公開ジョブは検査とビルドの成功を待つ。`just check` と `pnpm run check` はともに成功した。
