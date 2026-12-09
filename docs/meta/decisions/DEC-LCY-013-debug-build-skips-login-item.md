---
schema: decision
id: DEC-LCY-013
title: Debug ビルドはログイン項目に登録せず、残っている登録を外す
status: accepted
supersedes: []
superseded_by: []
requirements: ["REQ-LCY-001"]
based_on: ["DEC-SYS-027"]
---

# DEC-LCY-013 Debug ビルドはログイン項目に登録せず、残っている登録を外す

## 結論

Debug ビルドのアプリは、「ログイン時に起動」の値によらず、自分を `SMAppService.mainApp` に登録しない。起動したときと「ログイン時に起動」を変えたときは、登録されていれば外す。Release ビルドの振る舞い（`SPEC-LCY-001`）は変えない。

## 背景

Debug アプリの保存値は bundle ID（`io.github.koutyuke.capsaicin.debug`）ごとに1つで、すべての worktree と PR の Debug ビルドが共有する。一度「ログイン時に起動」をオンにすると、実機確認で `just start` したどの Debug アプリも、自分をログイン項目に登録する。2026-12-04 には、確認に使った worktree の Debug アプリが、次のログインで正式版と一緒に起動していた。開発機に正式版を入れている利用者にとって、意図しない2つ目の Capsaicin が動くことになる。

## 選択肢

- Debug ビルドでは登録せず、残っている登録を外す（採用）。
- 今のまま、確認の後で手でオフにする。保存値は worktree をまたいで残るので、確認のたびに同じことが起きうる（不採用）。
- Debug ビルドでは「ログイン時に起動」の項目を隠す。設定画面の構成が構成ごとに変わり、画面の確認が Release と食い違う（不採用）。

## 理由

- Debug アプリは確認のときだけ動かすもので、ログインで起動する必要がない。
- 起動時に外すので、これまでに登録された Debug アプリの項目も、次に Debug アプリを起動したときに片付く。
- 外すだけなら、`DEC-SYS-027` が許す範囲（Debug アプリによる mainApp の登録）を広げない。

## 影響

- `SPEC-LCY-001` に、Debug ビルドの扱いを書き足す。
- 「ログイン時に起動」で登録されることは、Debug ビルドでは確かめられない。`main` へのリリース用の PR で作る Release のプレビュー（`DEC-SYS-029`）で確かめる。署名と公証をした PR の Debug ビルド（`DEC-SYS-023`）も、Debug ビルドなので登録しない。
- Debug ビルドの設定画面には「ログイン時に起動」が残り、オンにしても効かない。

## 覆す条件

- Debug ビルドで、ログイン時の起動そのものを確かめる必要が出たとき。
