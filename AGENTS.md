# AGENTS.md

このリポジトリでエージェントが作業するときの前提。

## このリポジトリは何か

Capsaicin は、Mac のスリープを種類ごとに止め、止めている間は Caps Lock の LED を点灯させるメニューバーアプリである。Caps Lock の入力状態は変えず、LED だけを制御する。何を作るかは [`docs/product/`](docs/product/)、満たすべきことは [`docs/meta/requirements/`](docs/meta/requirements/)、振る舞いは [`docs/specs/`](docs/specs/) にある。

文書を足したり直したりする前に、[`docs/documentation-management.md`](docs/documentation-management.md) を読む。新しい ID は PM が割り当てる。作業の依頼に含まれていない ID を自分で振らない。

## 作業の進め方

- 作業はチケット（[`docs/meta/tasks/`](docs/meta/tasks/)）単位で進める。チケットの「範囲」に書かれたファイルだけを変更する。範囲外の変更が必要だと分かったら、変更せずに報告する。
- PM の指示がない限り、`git commit` や `git push` をしない。変更は作業ツリーに残し、PM がレビューしてからコミットする。
- ブランチの規則は [`DEC-SYS-014`](docs/meta/decisions/DEC-SYS-014-git-flow-branches-and-release-pull-requests.md) に従う。チケットで指示されたときは、作業ブランチを push し、`develop` への PR を作ってよい。スキル `capsaicin-release` による、オーナーが承認した `release/*` または `hotfix/*` の push を除き、`main`、`develop`、`release/*`、`hotfix/*` への push と、タグの作成と push はしない。マージはオーナーだけが行う。
- リリースの準備はスキル `capsaicin-release` で行う。push と PR の作成はオーナーの承認を得てから行う。
- 判断に迷ったら、推測で埋めずに報告する。確かめていない前提は仮説（`HYP-*`）として扱う。

## 画面とコマンドの名前

利用者への返答、報告、チケット、文書のどれでも、設定の項目、選択肢、メニュー項目、ボタン、アラート、CLI のサブコマンドとオプションを指すときは、実装にある名前をそのまま書く。画面の名前は「」で囲む。記憶や文書から写したり、意味から言い換えたり、縮めたりしない。名前が実装と違うと、利用者はどの項目のことか分からない。

- 書く前に実装から引く。画面の文言は `Sources/Capsaicin/**/*.xcstrings` の `ja` の値（英語で書くときは `en`）、CLI は `Packages/CapsaicinKit/Sources/CapsaicinIPC/CLIArguments.swift` にある。
- 判断・根拠・確かめ終えた仮説は、書いた時点の名前を残している。そこから名前を写さない。
- 利用者が実装と違う呼び方をしたら、実装の名前で言い直してから進める。どれを指すか決められなければ、候補を実装の名前で挙げて確かめる。
- macOS のシステム設定の名前は実装にないので、確かめた画面の表記で書く。確かめていなければ、そのことを書き添える。

## 破ってはいけないもの

1. **開発機に永続的なシステム変更をしない。** `sudo`、`pmset` の設定変更、`launchctl` の実行、LaunchAgents・LaunchDaemons・sudoers・PrivilegedHelperTools のシステム配置先への書き込み、SMAppService による登録（ヘルパーのデーモン、mainApp）を、ビルドでもテストでも手作業でも行わない。通常の開発ツールによるキャッシュ書き込みや、Xcode によるビルド済み `.debug` アプリの LaunchServices 登録は、この禁止に含めない。禁止対象を確かめる必要があるときは、手順を書いて PM に渡す。例外として、オーナーが確認の対象と手順を承認したときに限り、自分の worktree の Debug アプリの起動と終了（justfile の `app` グループのレシピを含む）、それに伴う Debug アプリ自身による mainApp の登録、状態の読み取りを行ってよい。範囲と、承認があっても行わないことは `DEC-SYS-027` にある。
2. **Caps Lock の入力状態を変えない。** LED の表示だけを扱う。
3. **root で行う処理を増やさない。** ヘルパーのデーモンが受け付けるのは決められた要求（`on` と `off`）だけにし、接続できる相手を同じ Team ID の Capsaicin に限る。ヘルパーにシェル、任意のパス、任意の環境変数を通さない。
4. **本番コードに `REQ-*` と `SPEC-*` を書かない。** 仕様との対応はテスト名が持つ。
5. **秘密情報をコードやログに書かない。**

## 開発環境

Apple Silicon の Mac、macOS 26 以上、Xcode 27.2（Swift 6.4）、flakes が有効な Nix を前提とする。`/usr/bin/xcode-select -p` が Xcode の Developer ディレクトリを指すことを確認する。プロジェクトから Xcode の選択やシステム設定は変更しない。

`nix develop` で devShell に入る。エージェントはシェルの状態に依存しないよう、リポジトリのルートから `nix develop --command just …` の形で実行する。`.envrc` は `use flake` だけを持つ。direnv は devShell に含めない。自動適用したい利用者が開発機に別途用意し、`direnv allow` を判断する。エージェントは実行しない。

just のレシピと `scripts/` のスクリプトが出すメッセージは英語で、コメントと docstring は日本語で書く。

Nix は以下のツールを `flake.lock` で固定して供給する。Swift コンパイラーと macOS SDK は Nix から入れず、ホストの `/usr/bin/xcrun` と `/usr/bin/xcodebuild` を使う。devShell は `mkShellNoCC` とし、`DEVELOPER_DIR` と `SDKROOT` は設定しない。SwiftLint に必要な Xcode のツールチェーン指定は、その呼び出しにだけ渡す。

| ツール                                 | 用途                                                                |
| -------------------------------------- | ------------------------------------------------------------------- |
| just、XcodeGen                         | コマンドの入口、`project.yml` からの Xcode プロジェクト生成         |
| Node.js 24、pnpm                       | Web サイトの開発、依存関係の管理、検証、ビルド                      |
| SwiftFormat（nicklockwood）、SwiftLint | Swift の整形、整形以外の lint                                       |
| clang-tools                            | C の clang-format                                                   |
| Prettier、markdownlint-cli2            | Markdown・YAML・JSON の整形、Markdown の lint                       |
| Taplo、shfmt、ShellCheck               | TOML の整形、シェルの整形と lint                                    |
| nixfmt、statix、deadnix                | Nix の整形、誤りや未使用の定義の検出                                |
| treefmt（treefmt-nix）                 | 各言語の formatter をまとめ、`nix fmt` と `just fmt` で共有する入口 |
| Python 3、PyYAML                       | 文書の TOML・YAML Front Matter・ID の検査と、検査スクリプトのテスト |
| dmgbuild                               | 配布する DMG のウインドウの見た目（背景とアイコンの配置）を作る     |
| Ruff                                   | Python スクリプトの整形と lint                                      |
| lefthook                               | Git フックの実行と、実行環境に lefthook があることの確認            |

アプリは `Sources/Capsaicin/`、CLI は `Sources/capsaicin-cli/`、C ヘルパーは `Sources/capsaicin-helper/` に置く。SwiftPM の3モジュールは `Packages/CapsaicinKit/` に置く。ソースはディレクトリ単位で指定しているので、既存フォルダーへの Swift ファイル追加で `project.yml` を編集する必要はない。ビルドとアプリのテストは必ずプロジェクト生成を先に実行する。

Web サイトは `site/` に置き、Astro で静的な HTML を生成する。構成は [`site/README.md`](site/README.md)、ソースの置き方の規約は `DEC-SYS-036` にある。ルートの treefmt と markdownlint は `site/` を対象から外す。

String Catalog は機能フォルダーごとに別のテーブルを置き、`Text` の `tableName` で指定する。雛形は `Sources/Capsaicin/MenuBar/MenuBar.xcstrings`、開発言語は `en` である。すべてのキーに英語と日本語の値を持たせる。Xcode は String Catalog を開くたびに独自の形（`"key" : value`、末尾の改行なし）で書き直すので、その形を正として自動整形の対象から除く。手で編集するときもこの形に合わせる。`bundle.localizedString(forKey:)` などでコードから動的に引くキーは、Xcode がコードから見つけられず `stale` を付けるので、`"extractionState" : "manual"` を付ける。`fmt-check` は `stale` のキーが残っていると失敗する。CLI の内部ターゲット名は `CapsaicinCLI` とする。アプリ名と大小文字だけが違うターゲット名にすると、中間出力が衝突するためである。生成物の名前は `capsaicin` のままである。

CLI とヘルパーはアプリの `Contents/Helpers/` に埋め込む。どちらもアプリに付属する非公開の実行ファイルなので同じ場所にまとめ、`Contents/MacOS/Capsaicin` との衝突も避ける。ヘルパーのデーモンの launchd の定義は、ビルドで構成ごとに作り、`Contents/Library/LaunchDaemons/` に置く（`DEC-HLP-005`）。クラッシュ時に起動し直す agent は持たない（`DEC-LCY-010`）。デーモンは、利用者がシステム設定で許可したときだけ root で動く。

## エージェントのスキル

Git で追跡するスキルは、このリポジトリの手順に依存する `capsaicin-release` だけとする。実体は `.agents/skills/` に置き、Claude Code が読む `.claude/skills/` からは相対パスの symlink を張る。他のファイルと同じく直接編集してレビューする。

それ以外のスキルは各自の好みで入れるものなので追跡しない。`.gitignore` が `.agents/skills/` と `.claude/skills/` の下の `capsaicin-release` 以外と、`skills-lock.json` を除外する。未追跡のファイルは新しい worktree に入らないので、委譲先の worktree でも使いたいスキルはユーザー単位の場所に置く。

`.agents/skills/` は自動整形と Markdown lint の対象から除く。手元にある未追跡のスキルを整形しないためである。`capsaicin-release` の品質はレビューで確かめる。

## 検証

変更後は `nix develop --command just check`、アプリの生成確認には `nix develop --command just build` を実行する。手元のビルドは ad-hoc 署名で、配布物は Release ワークフローで Developer ID により署名して公証する（`DEC-SYS-021`）。手元でヘルパーを確かめるときは、ビルド後に `just sign-debug` で Developer ID の証明書を使って署名し直す（`DEC-SYS-027`）。署名・公証済みの PR Debug ビルド（`S-Preview`、`DEC-SYS-023`）も使える。Debug の bundle ID は `io.github.koutyuke.capsaicin.debug`、Release は `io.github.koutyuke.capsaicin` である。

| レシピ             | 実行すること                                                                                                                                                                                |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `gen`              | `project.yml` から `Capsaicin.xcodeproj` を生成する                                                                                                                                         |
| `build`            | `gen` の後、arm64・macOS SDK を明示して Debug アプリをビルドする                                                                                                                            |
| `sign-debug`       | オーナーのキーチェーンの鍵で Debug アプリを署名し直す。既定は `Developer ID Application`。エージェントは承認を得て実行する（`DEC-SYS-027`）                                                 |
| `status`           | エージェントは承認を得て実行する（`DEC-SYS-027`）。Debug の bundle ID の全プロセスとこのチェックアウトのものか、スリープの状態を読む                                                        |
| `stop`             | エージェントはオーナーの承認を得て実行する（`DEC-SYS-027`）。Debug の bundle ID のアプリをすべて終了する                                                                                    |
| `start`            | エージェントは承認を得て実行する（`DEC-SYS-027`）。Debug の bundle ID のアプリが動いていなければ、このビルドを開いて起動を確かめる                                                          |
| `restart`          | エージェントはオーナーの承認を得て実行する（`DEC-SYS-027`）。ビルドに成功してから `stop`、`start` の順に実行する                                                                            |
| `build-release`    | `gen` の後、Release 構成のアプリをビルドする                                                                                                                                                |
| `dist`             | `build-release` の後、CI の署名のジョブへ渡す ad-hoc 署名の zip、見た目だけの DMG、`SHA256SUMS.txt` を `.build/dist/` に作る。利用者に渡す DMG は、署名のジョブが中のアプリを入れ替えて作る |
| `prepare-release`  | `develop`（緊急は `hotfix/*`）で、指定した部分（`major`・`minor`・`patch`）の版を上げてコミットし、材料を `.build/release/` に書く。push しない                                             |
| `test`             | `test-scripts`、`test-package`、`test-app` を実行する                                                                                                                                       |
| `test-scripts`     | 一時フィクスチャで文書・整形検査スクリプトをテストする。実際の formatter による Swift・JSON の不整形検出も含む                                                                              |
| `test-package`     | Xcode の Swift で3モジュールの Swift Testing を実行する                                                                                                                                     |
| `test-app`         | `gen` の後、アプリを起動しないテストでバンドルと埋め込んだ実行ファイルを検査する                                                                                                            |
| `fmt`              | treefmt で各言語と justfile を整形する。`nix fmt` も同じ設定・実行ファイルを使う                                                                                                            |
| `fmt-check`        | 一時コピー上で treefmt を実行し、元のファイルを変えずに各言語と justfile の整形差分を検出する。String Catalog に `stale` のキーがないことも確かめる                                         |
| `lint-code`        | SwiftLint、markdownlint-cli2、ShellCheck、Ruff、statix、deadnix を実行する                                                                                                                  |
| `lint-docs`        | `docs/documentation-management.md` が定める文書の構造と参照を検査する                                                                                                                       |
| `lint-build-tools` | devShell の just、XcodeGen、Node.js の版を `.github/build-tools.env` と、pnpm の版を `site/package.json` の `packageManager` と照合する。Sparkle の版は `project.yml` と照合する            |
| `lint`             | `lint-code`、`lint-docs`、`lint-build-tools` を実行する                                                                                                                                     |
| `check`            | `fmt-check`、`lint`、`test` を順に実行する                                                                                                                                                  |

Web サイトの検証は `just check` とは別に、devShell の `site/` で `pnpm install --frozen-lockfile` の後に `pnpm run check` を実行する。整形、lint、型、ビルド、内部リンクと画像の参照を検査する。ルートからは `nix develop --command bash -c 'cd site && pnpm install --frozen-lockfile && pnpm run check'` で実行できる。

文書の移行と衝突しないよう、`docs/` は自動整形と Markdown lint の対象から除き、`lint-docs` で構造を検査する。`*.tpl.*` は文書の構造検査から除く。移行中の文書で検査が落ちても、チケットの範囲外のファイルを直してはならない。

アプリは `.build/xcode/Build/Products/Debug/Capsaicin.app`、DerivedData は `.build/xcode/`、Xcode の SwiftPM 作業領域は `.build/spm/`、`swift test` の作業領域は `.build/swiftpm/` に置き、worktree ごとに分ける。検査スクリプトのフィクスチャ、整形検査の一時コピー、Python の bytecode（`PYTHONPYCACHEPREFIX`）、Ruff のキャッシュも `.build/` に置く。生成した `.xcodeproj`、`.build/`、`.direnv/` は Git に入れない。

開発ツールが通常のキャッシュをユーザー領域に書くことと、Xcode がビルド済み `.debug` アプリを LaunchServices に登録することは許可する。`HOME` や `CFFIXED_USER_HOME` は変更せず、SwiftPM と Swift マクロの標準の sandbox を使う。SwiftFormat には treefmt から `--cache ignore` を渡し、ユーザー領域にキャッシュを書かせない。

この許可はシステム設定や常駐処理の変更には及ばない。`sudo`、`pmset` の設定変更、`launchctl` は実行しない（オーナーが承認した Debug アプリの確認は例外で、範囲は `DEC-SYS-027` にある）。`~/Library/LaunchAgents`、`/Library/LaunchAgents`、`/Library/LaunchDaemons`、`/etc/sudoers`、`/etc/sudoers.d`、`/Library/PrivilegedHelperTools` への書き込みと、SMAppService による登録は禁止する（オーナーが承認した Debug アプリ自身による mainApp の登録を除く）。

Git フックが必要なら `nix develop --command lefthook install` を実行する。pre-commit はステージした内容に `fmt-check` を実行し、続けて `lint` を実行する。自動整形、自動ステージ、テストは行わない。treefmt の `--ci` はファイルを書き換えるため、検査として直接使わず `just fmt-check` を使う。
