---
schema: evidence
id: EVID-HLP-019
title: 管理者でないアカウントではヘルパーを使えず、/Applications の外のコピーからはヘルパーを管理できない
observed_on: 2026-12-04
environment: Tart の仮想マシンの macOS 26.6.2。管理者のアカウント admin と、userb（手順に応じて dseditgroup で admin グループに出し入れした）。直した版は ba6f735 の Release ビルドを Developer ID Application で署名したもの（公証なし）を /Applications に置いた
sources: []
---

# EVID-HLP-019 管理者でないアカウントではヘルパーを使えず、/Applications の外のコピーからはヘルパーを管理できない

## 確かめた事実

**管理者でないアカウント。** ヘルパーが「Enabled」の Mac で、管理者でない userb が直した版を開いた。

- 「Helper」の状態は「Administrators only」で、「Manage helper」の行にボタンがなかった。
- 「Sleep」の「Also prevent sleep from Apple menu」はオンのまま、注意の記号と「This setting can't be applied because this account is not an administrator.」が出た。この設定はオフにでき、オフにすると注意が消え、スイッチは無効になった。保存値は `blocksManualSleep: false` になった。
- メニューからの開始は拒まれた（オーナーが目視）。`capsaicin on` は終了コード 69 で、「error: couldn't turn on sleep prevention: the helper isn't installed; install or repair it in Settings」を出した。
- この間、`SleepDisabled` は一度も 1 にならなかった。

**抑止中に管理者でなくなる。** userb が管理者で抑止中に、admin グループから外した。

- userb の `capsaicin off` は成功し、`SleepDisabled` は 0 になった。
- 続く `capsaicin on` は終了コード 69 で拒まれた。設定ウインドウを開き直さなくても拒まれた。

**/Applications の外のコピー。** admin が ~/Applications に置いた直した版のコピーを開き、「Helper」の「Remove…」を押した。

- 削除の確認より先に、削除できない旨のエラーが出た（オーナーが目視）。
- コピーを開いても「Remove…」を押しても、デーモンの BTM の UUID と `runs` は変わらなかった。

**ほかの管理者による削除。** 管理者の userb が抑止中に、admin が「Helper」の「Remove…」で削除した。

- 管理者の認証は求められなかった。
- デーモンは 09:34:21 に終わり、`SleepDisabled` は 0 になった。userb のメニューは「Turn Sleep Prevention On」になり、userb の「Sleep」には「helper is not enabled」の注意が出た。
- 削除した admin の保存値では、ヘルパーが要る設定がオフになった。

## 確かめ方

- 管理者の出し入れは `dseditgroup -o edit -a userb -t user admin` と `-d` で行い、`dseditgroup -o checkmember -m userb admin` で確かめた。
- 画面はオーナーが見て、スクリーンショットを撮った。CLI と `SleepDisabled` の記録は `EVID-HLP-018` と同じ方法で取った。

## 適用範囲

ヘルパーの利用と管理を管理者に限る作り（`SPEC-HLP-001`、`SPEC-HLP-004`、`SPEC-SET-005`）が、アプリ、CLI、デーモンのどれでも効いていることの根拠に使える。

## 未確認のこと

- 管理者でなくなった後に開始を拒まれたときと、ほかの管理者に削除されたときの HUD は見ていない。管理者でないための拒否の表示は、管理者でないアカウントでの確認で見た。
- 削除で管理者の認証を求めないことは、今の仕様どおりの観測で、制限として確かめたものではない。
