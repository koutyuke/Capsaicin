---
schema: decision
id: DEC-SYS-037
title: develop にサイトの変更を取り込んだら GitHub Pages に自動公開する
status: accepted
supersedes: ["DEC-SYS-034"]
superseded_by: []
requirements: []
based_on: ["DEC-SYS-014", "DEC-SYS-015", "DEC-SYS-035"]
---

# DEC-SYS-037 develop にサイトの変更を取り込んだら GitHub Pages に自動公開する

## 結論

`develop` への push に `site/` 配下の変更が含まれたら、GitHub Actions の「Pages」でサイトを検査し、成功したビルドを [GitHub Pages](https://koutyuke.github.io/Capsaicin/) に公開する。`develop` からの手動実行でも同じ手順で公開する。

CI では変更したファイルにかかわらず、Ubuntu で「Website checks」を実行し、結果を「All checks passed」に含める。CI と「Pages」は共通のアクション `.github/actions/website-checks` で Node.js と pnpm の版を揃え、`site/` で `pnpm run check` を実行する。

## 背景

`main` はアプリのリリース時にだけ更新する。サイトの修正はアプリのリリースを待たずに公開したい。

## 選択肢

- 手動実行だけにすると、マージのたびに別途公開する必要があり、公開を忘れるおそれがある。
- `develop` への push ごとに公開すると、アプリだけを変更したときもサイトをビルドし直す。

## 理由

サイトの変更をマージする時点で公開を判断すれば、公開の操作を省ける。手動実行も残すと、障害から復旧した後にファイルを変更せず再公開できる。

## 影響

オーナーは初回の公開前に GitHub Pages の公開元を GitHub Actions に設定する。`site/README.md` だけの変更でも公開する。未リリースの機能を紹介する原稿は、リリースまで作業ブランチに置く。

## 覆す条件

`site/` の外の変更だけで再公開が必要になることが続いたら、対象のパスを見直す。
