---
schema: evidence
id: EVID-HLP-020
title: デーモンは複数のアカウントの要求を数え、最後の要求が消えるまで、自分が立てた SleepDisabled を下ろさない
observed_on: 2026-12-04
environment: Tart の仮想マシンの macOS 26.6.2。管理者のアカウント admin と、管理者にした userb が同時にログインしている。直した版は ba6f735 の Release ビルドを Developer ID Application で署名したもの（公証なし）を /Applications に置いた
sources: []
---

# EVID-HLP-020 デーモンは複数のアカウントの要求を数え、最後の要求が消えるまで、自分が立てた SleepDisabled を下ろさない

## 確かめた事実

`SleepDisabled` を 0.5 秒ごとに記録しながら、次を行った。

| 操作 | `SleepDisabled` |
| --- | --- |
| admin と userb の両方が `capsaicin on` で抑止を始め、userb が `off` にする | 1 のまま |
| userb がもう一度 `on` にしてから、userb のアプリを終了する | 1 のまま |
| admin が `off` にする | 0 になった |
| `sudo pmset -a disablesleep 1` で外から禁止した後、admin が `on`、`off` の順に行う | 1 のまま |
| admin が抑止中に、デーモンを `kill -9` で止める（09:31:31） | 一度も 0 にならなかった。09:31:32 に新しいデーモンが動き、`status` に警告は出なかった。その後の `off` で 0 になった |

## 確かめ方

`capsaicin on`・`off`・`status` を各アカウントで SSH から実行した。`SleepDisabled` は `pmset -g` で、デーモンの PID は `ps` で、0.5 秒ごとに記録した。

## 適用範囲

`SleepDisabled` の書き手をヘルパー1つにまとめる作り（`SPEC-HLP-002`、`SPEC-HLP-005`）が、アカウントをまたぐ要求、外部の禁止、デーモンの異常終了のそれぞれで働くことの根拠に使える。

## 未確認のこと

- 2つのアカウントのどちらかがファストユーザスイッチで裏にいるときと、画面から操作したときは確かめていない。
- Mac の再起動や電源断をまたいだときは確かめていない。
