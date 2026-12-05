# リリースの手順

オーナーがリリース用の PR を確認し、GitHub Release を公開する手順である。ブランチ、バージョン、ラベルの規則は `DEC-SYS-014`、PR の検査と公開の仕組みは `DEC-SYS-015`、プレリリースの決め方は `DEC-SYS-016` を参照する。

## 前提

- リリースの流れを試すときは、試運転用の分岐を足さず、`0.0.x` のバージョンで本番と同じ流れを通す。
- リリースの確認用ビルドと公開には、GitHub の Environment `release` に署名用の6つの secret が必要である。更新の配信の仕組みは `DEC-SYS-019`、署名と公証の方針は `DEC-SYS-021` を参照する。

## 署名用の Environment を用意する（初回だけ）

1. オーナーが GitHub のリポジトリで「Settings」→「Environments」→「New environment」を開く。名前に `release` を入力し、「Configure environment」を押す。
2. 「Required reviewers」にオーナーを登録する。オーナーが自分で起動した実行も承認できるよう、「Prevent self-review」はオフにする。「Allow administrators to bypass configured protection rules」をオフにし、「Save protection rules」で保存する。
3. 続く手順で、Sparkle の秘密鍵、Developer ID の証明書とパスワード、公証用のキーと2つの ID を登録する。
4. リポジトリの secret から移行するときは、Environment を使うワークフローが `develop` に入った後、`S-Preview` を付けた PR の確認用ビルドで、承認後に署名が通ることを確かめる。その直後に「Settings」→「Secrets and variables」→「Actions」でリポジトリ側の同名の6つを削除し、同じ確認用ビルドを再実行して、Environment の値だけで署名が通ることを確かめる。その変更が `main` に入るまでに `main` から `hotfix/*` を切るときは、その変更を含める。

## 更新の署名鍵を登録する（初回と、Environment へ移すとき）

オーナーが Mac のターミナルで行う。Xcode の Swift と、このリポジトリの Environment `release` に secret を登録できる GitHub CLI の認証が必要である。ログインキーチェーンを使う Sparkle の `generate_keys` は実行しない。秘密鍵を画面やログに出さないよう、シェルのトレース（`set -x`）を無効にしておく。

1. 所有者だけが読める一時フォルダーを作る。

   ```sh
   umask 077
   key_dir="$(mktemp -d "${TMPDIR:-/tmp}/capsaicin-sparkle.XXXXXX")"
   ```

   移行時は、控えにある既存の seed を `$key_dir/sparkle-ed-key.txt` に書き出し、手順3へ進む。初回は、32 バイトの seed を作り、base64 で保存する。

   ```sh
   head -c 32 /dev/urandom | base64 > "$key_dir/sparkle-ed-key.txt"
   ```

2. 次を `$key_dir/derive.swift` に保存する。標準入力の seed から、公開鍵だけを出力するスクリプトである。

   ```swift
   import CryptoKit
   import Foundation

   let input = String(decoding: FileHandle.standardInput.readDataToEndOfFile(), as: UTF8.self)
       .trimmingCharacters(in: .whitespacesAndNewlines)
   guard let seed = Data(base64Encoded: input), seed.count == 32 else {
       fatalError("seed must be 32 bytes base64")
   }
   let key = try Curve25519.Signing.PrivateKey(rawRepresentation: seed)
   print(key.publicKey.rawRepresentation.base64EncodedString())
   ```

   ```sh
   xcrun swift "$key_dir/derive.swift" < "$key_dir/sparkle-ed-key.txt"
   ```

   表示された公開鍵を `project.yml` の `SPARKLE_PUBLIC_ED_KEY` に設定する。Release の `Info.plist` の `SUPublicEDKey` に入る値である。秘密鍵はリポジトリに入れない。

3. 同じ seed を Environment `release` の secret に登録する。

   ```sh
   gh secret set SPARKLE_ED_PRIVATE_KEY --env release --repo koutyuke/Capsaicin < "$key_dir/sparkle-ed-key.txt"
   ```

4. `sparkle-ed-key.txt` の内容を、パスワードマネージャーと、暗号化したオフラインの外部メディアの2か所に控える。それぞれから取り出せることを確かめてから、一時フォルダーを片付ける。

   **秘密鍵をなくすと、以後の更新は利用者がアプリを手で入れ直すしかない。** Actions secret から秘密鍵を読み戻すことはできない。

   ```sh
   trash "$key_dir"
   unset key_dir
   ```

   ゴミ箱に移したこの一時フォルダーを Finder で選び、「今すぐ削除」で平文のファイルを消す。鍵をコピーしたクリップボードやエディターの保存内容にも残さない。

## Developer ID の証明書と公証用のキーを登録する（初回と、証明書を作り直したとき）

オーナーが Mac のターミナルで行う。1Password に保管した Developer ID Application 証明書の `.p12`、その書き出し用パスワード、App Store Connect の Team Key の `.p8`、Key ID、Issuer ID が必要である。シェルのトレース（`set -x`）を無効にし、値を画面やシェルの履歴へ書かない。

1. 所有者だけが読める一時フォルダーを作る。

   ```sh
   umask 077
   key_dir="$(mktemp -d "${TMPDIR:-/tmp}/capsaicin-developer-id.XXXXXX")"
   ```

   1Password から `.p12` を `$key_dir/developer-id.p12`、`.p8` を `$key_dir/AuthKey.p8` に書き出し、所有者だけが読めることを確かめる。

   ```sh
   chmod 600 "$key_dir/developer-id.p12" "$key_dir/AuthKey.p8"
   ```

2. ファイルの内容を標準入力から Environment `release` の secret に登録する。base64 の内容や Team Key を画面へ表示したり、別の平文ファイルへ保存したりしない。

   ```sh
   base64 -i "$key_dir/developer-id.p12" |
     gh secret set DEVELOPER_ID_P12_BASE64 --env release --repo koutyuke/Capsaicin
   gh secret set NOTARY_API_KEY --env release --repo koutyuke/Capsaicin < "$key_dir/AuthKey.p8"
   ```

3. 次の3つは、各コマンドの対話入力へ 1Password から値を貼り付ける。値をコマンドの引数に書かない。

   ```sh
   gh secret set DEVELOPER_ID_P12_PASSWORD --env release --repo koutyuke/Capsaicin
   gh secret set NOTARY_API_KEY_ID --env release --repo koutyuke/Capsaicin
   gh secret set NOTARY_API_ISSUER_ID --env release --repo koutyuke/Capsaicin
   ```

4. 一時フォルダーを片付ける。

   ```sh
   trash "$key_dir"
   unset key_dir
   ```

   ゴミ箱に移した一時フォルダーを Finder で選び、「今すぐ削除」で平文のファイルを消す。クリップボードにも値を残さない。

Developer ID Application 証明書の有効期限は 2027年12月17日である。期限の前に証明書を作り直し、`.p12` と `DEVELOPER_ID_P12_BASE64`、`DEVELOPER_ID_P12_PASSWORD` を差し替える。

## 署名のジョブを承認する

1. オーナーが GitHub の「Actions」で対象の実行を開く。実行の対象コミットと、そこで使うワークフローの変更を確認する。
2. 署名と公証のジョブが承認待ちになったら「Review deployments」を開き、`release` を選んで「Approve and deploy」を押す。
3. Release preview と Release では、署名と公証が成功すると Sign release appcast が承認待ちになる。同じ操作で承認する。

[GitHub Docs の承認手順](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/review-deployments)を参照する。

## 通常のリリース

1. `develop` で、エージェントにスキル `capsaicin-release` を使ってリリースの準備を進めるよう依頼する。
2. エージェントが示したバージョン、プレリリースにするか、PR の本文を確かめる。問題がなければ、ブランチの push と PR の作成を承認する。プレリリースにするかは、マージの前なら PR の `S-Prerelease` を付け外しして変えられる。
3. PR を開くと、Release preview ワークフローが確認用のビルドを作る。「署名のジョブを承認する」の手順で承認する。公開と同じ定義で appcast も作って検査するが、公開はしない。PR の `Release preview` コメントが `ready` になったら、「Download」から確認用の `Capsaicin-{バージョン}.dmg` をダウンロードする。コメントは種類ごとに1つで、ビルドの前に `building`、成功時に `ready`、失敗時に `failed` へ書き換わる。`ready` にはコミット、Release の版、署名と公証の状態、artifact の期限（7日間）、実行のログが表示される。

   Release の確認用ビルドは、インストール済みの正式版を置き換える。DMG を開き、`Capsaicin.app` を `Applications` のリンクへドラッグして「アプリケーション」フォルダーにコピーする。DMG をダウンロードしたフォルダーで、ファイル名を実際のものに置き換えて次を実行する。`codesign` の出力に `Authority=Developer ID Application`、両方の `spctl` の出力に `source=Notarized Developer ID` が含まれることを確かめる。その後、「アプリケーション」フォルダーからアプリを開き、実機で既存の機能が動くことを確かめる。

   ```sh
   spctl --assess --type open --context context:primary-signature -vv "Capsaicin-{バージョン}.dmg"
   codesign -dv --verbose=2 /Applications/Capsaicin.app 2>&1
   spctl --assess --type execute -vv /Applications/Capsaicin.app
   ```
4. 必要な修正を PR の本文に反映し、PR をマージする。マージした時点の本文がリリースノートになる。
5. マージすると、Release ワークフローが公開する。「署名のジョブを承認する」の手順で承認する。実行が成功と表示されても、ジョブが skipped なら公開されていない。実行のジョブの Package release、Sign and notarize、Sign release appcast、Publish がすべて成功したことと、GitHub Release が公開され、`Capsaicin-{バージョン}.dmg`、`SHA256SUMS.txt`、`appcast.xml` が添付されていることを確かめる。プレリリースにも `appcast.xml` は付くが、アプリに配信されるのは latest の安定版だけである。
6. DMG をダウンロードし、ファイル名を実際のものに置き換えて、このリポジトリのワークフローでビルドされたものかを確かめる。

   ```sh
   gh attestation verify "Capsaicin-{バージョン}.dmg" --repo koutyuke/Capsaicin
   ```

7. 「戻しマージ」へ進む。

v0.1.0 の利用者には、最初の Sparkle 対応版を手で入れ替えてもらう。v0.1.0 にはアプリ内の更新の仕組みがない。

## develop への PR の Debug 確認用ビルド

オーナーが GitHub に `S-Preview` ラベルを作り、同じリポジトリのブランチから `develop` へ向けた PR に付ける（`DEC-SYS-023`）。署名と公証には Environment `release` の5つの secret を使う。「署名のジョブを承認する」の手順で承認する。外部リポジトリからの PR では動かない。

```text
S-Preview を付ける／ラベルがある PR を更新する
  → Debug preview: building
  → ad-hoc ビルド → オーナーの承認 → 別ジョブでアプリと DMG を署名・公証
  → Debug preview: ready または failed
```

`Debug preview` コメントの「Download」から `Capsaicin-debug-pr{PR番号}-{コミットの先頭7桁}.dmg` を取得する。bundle ID は `io.github.koutyuke.capsaicin.debug` で、正式版と同時に入れられる。正式版を残すには、DMG 内の `Capsaicin.app` を別のフォルダーにコピーして `Capsaicin Debug.app` に改名し、それから「アプリケーション」フォルダーに移す。Sparkle による更新は無効である。artifact は7日間保持される。

ラベルを付けたまま head を更新すると作り直し、同じ PR の古い実行を取り消す。取り消した実行は結果のコメントを更新しない。手動で取り消して後続の実行がない場合は `building` のままなので、コメントの実行ログを確認する。ほかのラベルを付けただけでは作り直さない。

初回は、コメントが増えずに `building` から `ready` へ変わることと、コミットとファイル名が PR の head に一致することを確かめる。アプリを「アプリケーション」フォルダーへ移してから、「通常のリリース」の手順3の DMG 名とアプリのパスを置き換え、署名と公証を確かめる。実機では正式版との共存、更新が無効であること、既存の機能を確認する。push による作り直しと、失敗時の `failed` 表示も確かめる。Release の確認用ビルドでも、同じ状態の切り替えと既存コメントの更新を確認する。

## 緊急の修正

1. `main` から `hotfix/<内容>` を切り、リリース済みのバージョンに必要な修正を入れる。
2. `hotfix/<内容>` で、エージェントにスキル `capsaicin-release` を `patch` で使うよう依頼する。
3. 「通常のリリース」の手順2から7へ進む。

## 戻しマージ

1. `develop` に `origin/main` を merge commit で取り込み、`develop` を push する。
2. 開いている `release/*` があれば、そのブランチにも `origin/main` を merge commit で取り込み、push する。
3. `project.yml` のバージョンの行が競合したら、`MARKETING_VERSION` は取り込む側のブランチ（`develop` または `release/*`）の値を採り、`CURRENT_PROJECT_VERSION` は `origin/main` の値に1を足す。

リリース用ブランチの準備中に hotfix を公開すると、両方が同じ `CURRENT_PROJECT_VERSION` を持つ。そのまま公開すると Sparkle が更新を見つけられないので、PR policy は `main` への PR の `CURRENT_PROJECT_VERSION` が `main` の値より大きくなければ失敗し、マージを止める。

## 問題のある版を取り下げる

取り下げると、まだ更新していない利用者への配信が止まる。更新済みの利用者の版は戻らないので、その利用者には次の PATCH の版を出して直す。

1. GitHub の Releases で問題のある版を開き、編集画面で「Set as a pre-release」を有効にして保存する。タグや添付ファイルは削除しない。
2. 前の安定版が「Latest」と表示され、その版に `appcast.xml` が添付されていることを確かめる。別の版が latest なら、戻す安定版の編集画面で「Set as the latest release」を選んで保存する。
3. `https://github.com/koutyuke/Capsaicin/releases/latest/download/appcast.xml` を開き、1件の項目が前の安定版のアーカイブを指していることを確かめる。

最初の Sparkle 対応版を取り下げて v0.1.0 に戻す場合、戻り先には `appcast.xml` がないため、更新の確認は失敗する。配信を再開するには、修正版に署名済みの `appcast.xml` を添えて安定版として公開する。

## 失敗したとき

- ランナーの一時的な不調でワークフローが失敗したときは、同じワークフローを再実行する。
- PR の本文が空だと、確認用のビルドは appcast を作れずに `failed` になる。本文を直しても確認用のビルドは動き直さず、再実行も元のイベントの空の本文を使う。本文を直してから、PR のブランチに push するか、PR を閉じて開き直す。
- 再実行は、マージしたコミットのワークフローの定義で動く。ワークフローの誤りで公開できなかったときは、再実行では直らない。`main` から `hotfix/<内容>` を切ってワークフローを直し、公開できなかったバージョンをその hotfix で公開する（`DEC-SYS-029`）。タグがまだないので、`prepare-release` は使えない。`MARKETING_VERSION` はそのままにし、`CURRENT_PROJECT_VERSION` だけを `main` の値より1つ上げてコミットする。
- PR をマージした後にコードを直す必要があるときは、`v*` のタグを削除も更新もせず、次の PATCH のバージョンを出す。
- 公開済みの GitHub Release は immutable なので、添付ファイルを差し替えられない。問題のあるバージョンはリリースノートで知らせ、次の PATCH のバージョンを出す。
