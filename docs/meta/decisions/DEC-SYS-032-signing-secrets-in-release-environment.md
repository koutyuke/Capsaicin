---
schema: decision
id: DEC-SYS-032
title: 署名の secret を承認の要る Environment に置き、公開を1つずつ行う
status: accepted
supersedes: []
superseded_by: []
requirements: []
based_on: ["DEC-SYS-019", "DEC-SYS-021", "DEC-SYS-023", "DEC-SYS-029"]
---

# DEC-SYS-032 署名の secret を承認の要る Environment に置き、公開を1つずつ行う

## 結論

- Sparkle の秘密鍵、Developer ID の証明書とパスワード、公証用のキーと2つの ID の6つは、リポジトリの Actions secret ではなく、GitHub の Environment `release` にだけ置く。
- `release` の「Required reviewers」はオーナーにする。管理者による承認の省略はオフにし、オーナーが自分で起動した実行も承認できるよう「Prevent self-review」はオフにする。ブランチの制限は付けない。
- secret を使うジョブ（`sign-and-notarize.yml` と `release-appcast.yml` のジョブ）に `environment: release` を付ける。呼び出し元のワークフローは、今までどおり secret の名前を渡す。
- `release.yml` の公開は、マージされた同じリポジトリの `release/v*` と `hotfix/*` の実行だけを `release-publish` のグループに入れ、1つずつ行う。待っている実行は取り消さない。

## 背景

リポジトリの Actions secret は、そのリポジトリにブランチを push できる人なら、`pull_request` で動く自分のワークフローの定義から読める。署名の鍵が漏れると、利用者の Mac に届く更新を偽造できる。配布するアプリとして、鍵を使うたびにオーナーが確かめる仕組みが要る。

また、リリースと hotfix のマージが近い時刻に重なると、公開のジョブが並んで走り、appcast を互いに上書きするおそれがあった。

## 選択肢

- Environment に置き、承認を要する（採用）。
- リポジトリの secret のままにし、ブランチの保護だけで守る。`pull_request` の実行は PR のブランチの定義で動くので、守れない（不採用）。
- Environment のブランチの制限で、`main` などからの実行だけに絞る。確認用のビルド（`DEC-SYS-023`、`DEC-SYS-029`）は `refs/pull/<番号>/merge` で動くので、制限すると署名できない（不採用）。

## 理由

- 承認を要すれば、鍵を使う実行のたびにオーナーが中身を確かめられる。書き換えたワークフローが鍵に届くには、オーナーの承認が要る。
- 呼び出し元から secret の名前を渡し続けても、値は Environment のものが使われる。2026-12-03 に、リポジトリの secret を消した状態で確認用のビルドを動かし、承認の後に Environment の値だけで署名と公証が通ることを確かめた（PR #30）。

## 影響

- 確認用のビルドとリリースのたびに、オーナーが GitHub で承認する。登録と承認の手順は `docs/manual/release.md` にある。
- エージェントが使う `gh` のトークンに `workflow` の権限があると、ワークフローを書き換えて push し、承認も API で行えてしまう。この Mac のトークンからは `workflow` の権限を外し、ワークフローを変える PR を push するときだけ一時的に戻す。
- Sparkle の鍵を使う appcast の署名は、次のリリースの確認用ビルドで初めて Environment から動く。
- この変更が `main` に入るまでに `main` から `hotfix/*` を切るときは、この変更を含める。`main` のワークフローはリポジトリの secret を読もうとするが、もう値がないためである。

## 覆す条件

- GitHub の Environment の承認を、エージェントのトークンや第三者が省略できると分かったとき。
- 確認用のビルドの頻度が上がり、毎回の承認が運用を止めるようになったとき（鍵を分けるなどを比べ直す）。
