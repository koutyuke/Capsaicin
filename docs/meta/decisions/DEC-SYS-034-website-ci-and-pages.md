---
schema: decision
id: DEC-SYS-034
title: Web サイトを PR ごとに Linux で検査し、develop からの手動実行で GitHub Pages に公開する
status: superseded
supersedes: []
superseded_by: ["DEC-SYS-037"]
requirements: []
based_on: ["DEC-SYS-014", "DEC-SYS-015", "DEC-SYS-035"]
---

# DEC-SYS-034 Web サイトを PR ごとに Linux で検査し、develop からの手動実行で GitHub Pages に公開する

## 結論

### CI（`.github/workflows/ci.yml`）

Ubuntu のジョブ「Website checks」を CI に加え、「All checks passed」が待つジョブに含める。変更したファイルにかかわらず、CI が動くたびに実行する。ジョブは `site/` で次を確かめる。

1. 整形
2. lint とアクセシビリティ
3. 型
4. 本番のビルド
5. ビルドした HTML の内部リンクと画像の参照切れ（公開先と同じ `/Capsaicin/` の配下に置いて確かめる）

Node.js は `.github/build-tools.env` の版を入れ、pnpm は `site/package.json` の `packageManager` の版を使う（`DEC-SYS-035`）。macOS のジョブ（`DEC-SYS-015`）は変えない。

### 公開（`.github/workflows/pages.yml`）

- `develop` から手動で実行したときだけ動く。手動の実行を公開の承認とする。
- CI と同じ検査を通ったビルドだけを GitHub Pages に公開する。
- 公開先は `https://koutyuke.github.io/Capsaicin/` である。
- アプリのリリース（`DEC-SYS-014`）とは連動しない。

### 原稿の扱い

`develop` のサイトはいつ公開してもよい状態に保つ。まだリリースしていない機能を説明する原稿は、作業ブランチに置いたままにする。リリース後にその原稿を取り込む手順は、この判断では決めない。

## 背景

サイトを GitHub Pages で公開する（`DEC-SYS-035`）。必須のチェックは「All checks passed」で、このジョブは待っているジョブのどれかが skipped でも失敗する（`DEC-SYS-015`）。`develop` には次の版の変更が入り、`main` はアプリのリリースのときだけ進む（`DEC-SYS-014`）。devShell は Apple Silicon の macOS 向けにしか組んでいない。

## 選択肢

- サイトに関わる変更のときだけ検査する。job の条件で飛ばすと、ゲートがサイトに触れない PR をすべて失敗にする。ゲートで skipped を許すか、ジョブの中で変更を判定すると、判定の仕組みが増える（不採用）。
- 別のワークフローで検査する。必須のチェックから外れ、検査に通らなくてもマージできる（不採用）。
- devShell を Linux にも組み、CI で `nix develop` を使う。版の出どころは Nix だけになるが、flake が分岐し、CI に Nix の評価の時間が乗る（不採用）。
- `main` から公開する。アプリのリリースまでサイトの直しを出せず、サイトだけの直しにリリースか hotfix の手順が要る（不採用）。
- `develop` への push で自動で公開する。公開するつもりのない変更まで出る（不採用）。

## 理由

- 常に実行すれば、判定の仕組みもゲートの例外も要らない。Ubuntu のジョブは macOS のジョブより短く、CI の待ち時間を延ばさない見込みである。
- Node.js の版の照合は、just と XcodeGen と同じ仕組みで済む。
- 手動の実行を承認にすると、公開の操作が1回で済み、公開したいときだけ出せる。

## 影響

- サイトに触れない PR でも、Ubuntu のランナーを1つ使う。
- リポジトリの設定で、GitHub Pages の公開元を GitHub Actions にする必要がある。これはオーナーが行う。
- 未リリースの機能の原稿は、リリースまで作業ブランチで待つ。取り込みを忘れると、サイトがアプリより古いままになる。

## 覆す条件

- Ubuntu のジョブが macOS のジョブより長くなり、CI の待ち時間を延ばすようになったら、実行の条件を見直す。
- サイトの原稿の取り込みを何度も忘れるようなら、リリースの手順に組み込むかを見直す。
- 独自ドメインに移ったら、公開先と `/Capsaicin/` の前提を見直す。
