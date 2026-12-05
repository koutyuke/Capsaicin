---
schema: evidence
id: EVID-CLI-001
title: CLI のソケットは利用者ごとの一時フォルダーにでき、ほかのアカウントが古い場所に先にフォルダーを作っても CLI は動く
observed_on: 2026-12-04
environment: Tart の仮想マシンの macOS 26.6.2。アカウント admin（UID 501）と userb。直した版は ba6f735 の Release ビルドを Developer ID Application で署名したもの（公証なし）を /Applications に置いた
sources: ["docs/manual/verification/cli-launch.md"]
---

# EVID-CLI-001 CLI のソケットは利用者ごとの一時フォルダーにでき、ほかのアカウントが古い場所に先にフォルダーを作っても CLI は動く

## 確かめた事実

v0.2.0 が使っていた admin のソケットの場所 /private/tmp/io.github.koutyuke.capsaicin-501 を、userb が先に作った（`drwx------`、持ち主は userb）。その後で admin が直した版を開いた。

- admin の `capsaicin status`、`on`、`off` はどれも動いた。
- ソケットは `$(getconf DARWIN_USER_TEMP_DIR)io.github.koutyuke.capsaicin/ipc.sock` にでき、ソケットは `srw-------`、フォルダーは `drwx------` で、どちらも持ち主は admin だった。

## 確かめ方

1. admin の v0.2.0 が作った古いフォルダーを片付け、userb で `mkdir -m 700 /private/tmp/io.github.koutyuke.capsaicin-501` を実行した。
2. admin で直した版を開き、`capsaicin status`、`on`、`off` を実行した。
3. `ls -ld` で、古い場所と新しい場所の持ち主と権限を確かめた。

## 適用範囲

CLI とアプリをつなぐソケットを、ほかのアカウントが先回りして作れない場所に置いたことの根拠に使える。

## 未確認のこと

- 長く動かし続けたときに、OS の定期清掃がソケットとフォルダーを消さないことは、実機では確かめていない。
- SSH から `sudo -u` で別のアカウントの CLI を実行すると、アプリを起動できずに失敗する。画面のない経路の制約で、ログインしている利用者の使い方では起きない。
