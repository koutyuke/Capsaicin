---
schema: evidence
id: EVID-HLP-018
title: 直した版は v0.2.0 のデーモンを世代で見分けて登録し直し、v0.2.0 のコピーによる付け替わりは開き直すと戻る
observed_on: 2026-12-04
environment: Tart の仮想マシンの macOS 26.6.2。管理者のアカウント admin と、管理者でないアカウント userb。直した版は ba6f735 の Release ビルドを Developer ID Application で署名したもの（公証なし）を /Applications に置いた。旧版は v0.2.0 の配布物
sources: []
---

# EVID-HLP-018 直した版は v0.2.0 のデーモンを世代で見分けて登録し直し、v0.2.0 のコピーによる付け替わりは開き直すと戻る

## 確かめた事実

**v0.2.0 からの入れ替え。** v0.2.0 のヘルパーが「有効」で、userb の v0.2.0 が抑止していて `SleepDisabled` が 1 の状態から、admin で /Applications の v0.2.0 を直した版に置き換えて開いた。

- 開いた時点（09:15:23）で、`smd` が古い登録を外し（`unregisterLaunchItem`）、v0.2.0 のデーモンは「Helper SIGTERM cleanup succeeded」をログに残して終わった。`SleepDisabled` はこのとき 0 になった。
- 以後のデーモンは /Applications/Capsaicin.app/Contents/Helpers/capsaicin-helper（直した版）から動いた。admin の「Helper」は「Enabled」だった。
- userb の v0.2.0 は「オン」の表示のまま「couldn't prevent system sleep」の警告を出し、禁止は戻らなかった。v0.2.0 のアプリは、登録し直しで外れた禁止を立て直さないことがある。

**v0.2.0 のコピーによる付け替わり。** 直した版の登録が /Applications から有効な状態で、管理者でない userb が ~/Applications に置いた v0.2.0 のコピーを開いた。

- userb の設定に v0.2.0 が記録した版（`helperRegisteredBundleVersion = 5`）が残っていると、コピーは登録し直さず、付け替わらなかった。
- この記録を消してから開くと、コピーが登録し直し、デーモンは /Users/userb/Applications/Capsaicin.app/Contents/Helpers/capsaicin-helper から root で動いた。記録は userb 自身の設定なので、userb が自分で消せる。
- 付け替わっている間、admin の `capsaicin on` は終了コード 69（「couldn't prevent system sleep」）で拒まれ、`SleepDisabled` は 0 のままだった。直した版のアプリが、古い世代のデーモンとヘルパーの機能を始めないためである。
- admin が直した版を開き直すと、1分以内に登録が /Applications に戻った。その後の `on` で 1、`off` で 0 になった。

## 確かめ方

- 管理者を2人用意する手間を省くため、操作の多くは SSH から CLI（`capsaicin on`・`off`・`status`）で行い、画面はオーナーが見た。
- `SleepDisabled` は `pmset -g` で、デーモンの PID と実行ファイルは `ps` と `sfltool dumpbtm` の `program identifier`、`parent bundle version`、`pid`、`runs` で、0.5 秒ごとに記録した。
- `smd` とデーモンのログは `log show` で読んだ。

## 適用範囲

- 起動時に空の辞書で世代を確かめ、世代のないデーモンを登録し直す処理（`SPEC-HLP-007`）が、v0.2.0 から上げたときに働くことの根拠に使える。
- 古い版のコピーを使えば、管理者でない利用者でもヘルパーの登録を自分のコピーに付け替えられることと、その間は直した版の抑止が始まらないことの根拠に使える。

## 未確認のこと

- 付け替わっている間に、userb が v0.2.0 のコピーで Mac 全体のスリープを禁止できるかは、この確認では試していない。
- 公証した配布物と、Sparkle による更新で置き換えたときは確かめていない。
