---
name: upstream-merge
description: pooza/mastodon を upstream の新しい版へ追従させる。衝突の SAME/FORK トリアージ、取りこぼし検査、テーマ・タグセット・用語の定例作業、検証、6 台適用後の後始末まで。「4.7.2 が出ました」のように上流の版が出たときに呼ぶ。
disable-model-invocation: true
---

# upstream 追従（版上げ）

⚠⚠ **正本はこのファイル。** [docs/CLAUDE.md](../../../docs/CLAUDE.md) の「upstream 追従の手順」はここへのポインタ。

🔴 **外へ書く step を含む**（push・タグ・`stable/*` の付け替え・作業ブランチの削除）ので明示呼び出し専用。

## 全体の流れ

```text
upstream (tag) → merge/<版>/bshockdon → merge/<版>/curesta
                                      → merge/<版>/delmulin
```

派生ブランチに **upstream を直接マージしない。**必ず bshockdon 経由で流す。

| | やること | 節 |
| --- | --- | --- |
| 1 | 衝突の切り分け（SAME / FORK トリアージ） | [§1](#1-衝突の切り分けsame--fork-トリアージ) |
| 2 | 取りこぼし検査 | [§2](#2-取りこぼし検査) |
| 3 | 衝突しないのに壊れる箇所 | [§3](#3-衝突しないのに壊れる箇所最重要) |
| 4 | 版ごとの定例作業 | [§4](#4-版ごとの定例作業) |
| 5 | 検証 | [§5](#5-検証) |
| 6 | CI | [§6](#6-ci) |
| 7 | 後始末（6 台へ適用してから） | [§7](#7-後始末6-台への適用が終わってから) |

**RC が出たらステージング 3 台向けにマージを始める。**目的は **stable リリース当日に本番へデプロイできる状態を作っておくこと**で、本番に RC を載せるためではない。RC 期間のステージング適用は [staging-rc](../staging-rc/SKILL.md) へ。

⚠ **RC 期間にモロヘイヤ側でやることは無い。**この期間の作業は `pooza/mastodon` の 3 ブランチのマージとステージング適用に閉じる。パッチリリース（4.6.x 等）は差分が小さければ手で流す。

## このスキルはブランチを自分で見分ける

同梱スクリプトは `dist/servers/` のブランチ固有の nginx 設定でインスタンスを判定する（`mstdn.b-shock.org.conf`→bshockdon / `precure.ml.conf`→curesta / `mstdn.delmulin.com.conf`→delmulin）。⚠ 4.7 までは `config/themes.yml` の登録テーマで見分けていたが、5.0 で独自テーマが無くなり 3 ブランチとも同じ形になった（#1005）。⚠⚠ **3 ブランチでこのスキルの中身を分岐させない。**ファイルが同一なら bshockdon→派生のマージで衝突しない。

## 1. 衝突の切り分け（SAME / FORK トリアージ）

マージベースは「stable-4.x が main から分岐した地点」まで遡るため、**衝突の大半はフォークと無関係な「4.x へのバックポート vs main の本流版」**になる。4.7.0-rc.1 では 58 件中 28 件がこれだった。

```bash
.claude/skills/upstream-merge/scripts/triage.sh v4.6.6   # 直前のリリースタグ
```

各衝突ファイルの HEAD 版を直前のリリースタグと突き合わせ、同一なら **フォーク改変ゼロ＝上流版を丸ごと採用してよい**と機械的に判定する。

🔴 **FORK 側を `git checkout --ours` で丸ごと採ってはいけない。**上流がそのファイルに加えた変更まで捨てることになる。**上流版を土台に、フォーク改変だけを再適用する**のが原則（例外は README.md のように上流を全面置換しているファイルだけ）。

## 2. 取りこぼし検査

解決後、**集合比較で漏れを検出する。**⚠ 目視で「たぶん大丈夫」と判断しない。

```bash
.claude/skills/upstream-merge/scripts/leftovers.sh <上流タグ> <前タグ> <ブランチ>
```

- `上流変更の取りこぼし疑い` … 上流と差異があるのに、フォークが改変しているファイルではない
- `フォーク改変の消失疑い` … フォークが改変しているのに、上流と差異が無くなっている

⚠ 上流がファイルを移動した場合は新旧パスの対で出るので、それだけは正常。

## 3. 衝突しないのに壊れる箇所（最重要）

**フォーク独自ファイルは上流のリネーム・依存削除に追従しないが、衝突としては現れない。**マージ後に必ずビルドを通すこと。4.7 で実際に踏んだ 3 件:

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| `lib/mastodon/version.rb` が 4.7.6 になる | major/minor は上流、patch だけ旧版が残る混成を自動マージが作る | フォークは version.rb を改変していないので上流版で上書き |
| テーマ SCSS がビルド不能 | 上流が `styles/mastodon/theme/` → `tokens/` にリネーム。独自エントリポイントは追従しない | 当時はエントリポイントの再同期で対処（5.0 で不要になった。§4） |
| `Rolldown failed to resolve import "react-overlays/Overlay"` | 上流が react-overlays を依存ごと撤去 | §4 のタグセット移植 |

5.0 で踏んだもの（#996）。⚠⚠ **5.0 は WebUI を作り直した版で、旧 UI の部品に入れた改変は衝突もビルドエラーも出さずに死ぬ**（ファイルは残るが画面に出ない）:

| 症状 | 原因 | 対処 |
| --- | --- | --- |
| 投稿メニュー・タグセット・ナビのリンクが画面から消える | 旧 UI の部品（`status_action_bar`・`compose_form.jsx` など）が使われなくなった | 新 UI の部品へ移植（#988・#989・#991）。差し込みは spec/fork がガード（#1030） |
| 横長のカスタム絵文字が潰れる | 基本の `.emojione` が上流値に戻り、本文・プロフィールは CSS Modules（`*.module.scss`）へ移って改変が届かない | 新しい場所へ改変を当て直す（#1020）。spec/fork がガード |
| 独自テーマを登録したままだとビルドが落ちる | `config/themes.yml` が `path` + `colors` 形式に変わり、旧テーマの SCSS が上流で消えたファイル（`fonts/syne`）を読む | テーマカラーとして作り直した（#1005、§4） |
| `/robots.txt` が 404 | 上流が `public/robots.txt` を消して `RobotsController` と管理画面の設定に移した | 設定の流し込みと nginx の location（chubo2 infra-mastodon.md、#1008） |
| nightly のテーマ検査が落ちる | `themes.yml` の新しい形式を読めなかった | 両方の形式を読むように直した（48cf112eaf） |
| 自分のブーストが自分のホームに出なくなる | 上流が設定を足し、初期値を新しい挙動にした | 初期値を以前の挙動に戻した（#1027）。**上流が設定を足したら、版上げのたびに `UserSettings` の差分を見る** |

## 4. 版ごとの定例作業

### テーマカラー（#1005）

5.0 から独自テーマは default テーマの「テーマカラー」。独自 9 色は [tokens/theme/_fork_colors.scss](../../../app/javascript/styles/mastodon/tokens/theme/_fork_colors.scss)（3 ブランチ共通）にあり、上流の `tokens/index.scss` に書き足したのは読み込みの 4 行だけ。

- **`config/themes.yml` が衝突したら上流版を土台に**、各ブランチの独自色を `colors` の先頭に足し直す（先頭がフォールバック先。上流の 5 色は後ろに残す）
- **上流が 1 色の中身（`base-<色>` の変数の組）を変えたら、独自色にも写す。**独自色は上流の `tokens/theme/_dark.scss`・`_light.scss` の `base-<色>` と同じ変数を並べている:

```bash
git diff <前タグ> <新タグ> -- app/javascript/styles/mastodon/tokens/
```

- 配線（読み込み・登録・表示名）は [spec/fork/theme_colors_guard_spec.rb](../../../spec/fork/theme_colors_guard_spec.rb) が見る
- 4.7 までの「テーマエントリポイントの再同期」（`theme-resync.py`）と、独自テーマの SCSS（bshockdon の `bshock.scss`・共通の `_economy.scss`）は、5.0 で読まれなくなったので消した（#996）。⚠ 派生の `cure-*.scss`・`dai.scss` ほかも同じく読まれていない

### 実況タグセットのミラー（#905・#989）

[tagset.tsx](../../../app/javascript/mastodon/features/compose/components/tagset.tsx) は、5.0 の新 UI の投稿欄で upstream の `components/language.tsx`（`LanguageButton`）と同じ並びに置き、一覧は設定メニューと同じ `Menu` 部品で組んでいる。**版上げのたびに、この 2 つの差分を見て同じ変更を写す**:

```bash
git diff <前タグ> <新タグ> -- app/javascript/mastodon/features/compose/components/language.tsx app/javascript/mastodon/features/compose/components/settings.tsx app/javascript/mastodon/components/menu/
```

- 投稿欄への配置（`features/compose/form.tsx`）・投稿メニューの「削除してタグづけ」（`components/status/hooks.ts`）・ナビの links.json の区画（`features/navigation_panel/index.tsx`）の差し込みは [spec/fork/new_ui_fork_guard_spec.rb](../../../spec/fork/new_ui_fork_guard_spec.rb) が見る（#1030）。マージで消えたら CI が落ちる
- 4.7 までの旧 UI 版 `tagset_dropdown.tsx`（`language_dropdown.tsx` のミラー）は #1030 で撤去した

### 用語ポリシーの再適用

```bash
.claude/skills/upstream-merge/scripts/terms-grep.sh
```

いずれも**ヒット 0 件**が正常。ブランチに応じて curesta 用の検査（投稿→キュア！ / ブースト→リキュア！）を足す。

🔴 **RC では ja 翻訳が更新されていないことが多く、置換対象が現れないことがある**（4.7.0-rc.1 がそうだった）。⚠⚠ **stable で Crowdin の ja が入った時点で必ず再チェックする。**

続けて、上流の用語の変化を台帳 [docs/terminology.md](../../../docs/terminology.md) へ反映する（#1004）:

```bash
.claude/skills/upstream-merge/scripts/terms-diff.py <前の版> <今回の版>            # 改称・キーの入れ替え・ja 訳の確定
.claude/skills/upstream-merge/scripts/terms-diff.py <前の版> <今回の版> --ledger   # 台帳に載せたキーの現状
```

- 機能の名前が変わっていたら台帳に行を足す。ja の訳が付いたら「状態」を確定にする
- ⚠⚠ **台帳の状態が変わったら pooza/capsicum と pooza/mulukhiya-toot-proxy に issue を立てて知らせる**（`pooza/mastodon#1004` と台帳へのリンクを付ける）
- ⚠ 訳が付くまでは 4.7 の用語を続投する。英語から訳語を先回りして決めない

⚠ このスクリプトは**手元で当てるためのもの**。CI のゲートは別にあり、uppercase は stylelint、トゥートと キュア！置換は [spec/fork/terminology_guard_spec.rb](../../../spec/fork/terminology_guard_spec.rb) が見る（#972）。**手で直すのはここ、落ちるのはあちら**という役割分担。

## 5. 検証

```bash
bundle install && yarn install --immutable
bundle exec rubocop                 # offense 0 が正常
yarn build:production               # フォーク独自ファイルの破損はここでしか出ない
bundle exec rspec spec/fork         # ⚠ PostgreSQL 必須
```

⚠ `bundle exec rubocop` は **`bundle install` 済みでないと動かない。**上流の版上げで Gemfile.lock が進むと必ず失敗するので、マージ直後は入れ直す。

ビルド後、独自色が CSS に入っているかを確かめる:

```bash
grep -o '\[data-theme-color=[^]]*\]' public/packs/assets/themes/default-*.css | sort -u   # 独自 9 色と上流の lime / pink / orange / cyan
```

**6 台へ適用したあとの外形確認は [release-verify](../release-verify/SKILL.md) へ。**

## 6. CI

上流の CI ワークフローは**すべて削除**し、[fork-ci.yml](../../../.github/workflows/fork-ci.yml) 一本に置き換えている。回るのは **spec/fork（PostgreSQL 込み）**と、**変更ファイルに限定した** ESLint / stylelint / RuboCop。手元で spec/fork を回せなくても CI が拾う。

手元の pre-commit（[.husky/pre-commit](../../../.husky/pre-commit)、#974）も**ステージした Ruby だけ RuboCop** に掛けるフォーク独自版。⚠ 上流がこのファイルを変えると衝突するが、**上流版（`yarn lint-staged`）は採らない**。マージの締めコミットでは走らないので、マージ後の検証は §5 が受け持つ。

通しのアセットビルドは [fork-assets-nightly.yml](../../../.github/workflows/fork-assets-nightly.yml) に分離している（#912）。**版を本番へ適用する前に一度回しておく。**

⚠ **schedule / workflow_dispatch はデフォルトブランチ（bshockdon）の定義しか起動できない。**RC 期間に `merge/**` を検査したいときは、手動実行の `ref` にブランチ名を渡す。

⚠ **push トリガーはブランチ名で絞っている**（`merge/**` / `stable/**` / 3 つのインスタンスブランチ）。**作業ブランチの命名規則を変えたらここも直す。**4.7 の追従では `work/4.6/**` のまま残っていたため、`merge/4.7/*` への push で CI が一度も走らなかった。

🔴 **`merge/**` が緑でも instance ブランチへ戻した push で落ちることがある。**Tier 1/2 は**変更ファイルに限定**して lint するため、**比較の基点が変わると検査対象も変わる**。2026-08-21 の 4.7.0 では、`merge/4.7/*` では対象外だった `styles/mastodon/tokens/theme/_economy.scss` が curesta / delmulin の instance ブランチ側で対象に入り、**#907 で書いた解説ブロックの空コメント 2 行**（`scss/comment-no-empty`）で落ちた。⚠⚠ **版上げの検証は instance ブランチへ戻した後の CI まで見る。**

## 7. 後始末（6 台への適用が終わってから）

**版上げは 6 台へ適用して終わりではない。**次の 4 つまでが 1 セット:

```bash
.claude/skills/upstream-merge/scripts/finalize.sh 4.7.2            # 確認だけ（既定）
.claude/skills/upstream-merge/scripts/finalize.sh 4.7.2 --execute  # タグ・stable・削除を実行
```

1. **リリースタグ** … `v<上流版>-<インスタンス>` の軽量タグ（例 `v4.7.2-curesta`）
2. **切り戻し先** … `stable/<系列>/<インスタンス>`（例 `stable/4.7/curesta`）
3. **作業ブランチの削除** … `merge/<系列>/<インスタンス>`。instance の祖先であることを確かめてから
4. **chubo2 の適用版の記述を更新** … [infra-mastodon.md](https://github.com/pooza/chubo2/blob/main/docs/infra-mastodon.md) の「Mastodon 本体のアップグレード」冒頭にある「**<日付> に <版> を適用し、6 台とも instance ブランチ = <版>。**」を書き換えて main へ直コミット。⚠ スクリプトは chubo2 に触らないので手で行う（最後に案内が出る）

⚠ 4 は 4.7.2・4.7.3 の 2 版にわたって「4.7.1」のまま放置されていた（2026-10-02 に発覚）。

🔴 **タグは版ごと、`stable/*` と `merge/*` は系列ごと。**`stable/4.7/*` は 4.7.0 で作って終わりではなく、**パッチリリースのたびに前進する移動ブランチ**（4.7.2 適用後はそこを指している）。「その版のスナップショットを新しく作る」ではないので、既存を fast-forward させる。⚠ fast-forward にならないときはスクリプトが止まる。巻き戻し先を壊すので自動で force しない。

🔴 **タグと `stable/<版>/*` は必ずしも同じコミットにならない。**タグは「その版としてのフォークの到達点」なので **instance ブランチの先端**に、`stable/<版>/*` は「本番が走っているコミット」なので**適用したコミット**に置く（4.7.0 では版上げ後に足した docs コミット 1 本ぶんずれた）。⚠ 既定では両方とも instance の先端を指すので、**ずれている版では `--applied <commit>` で適用コミットを渡す。**

⚠ **DB のスナップショットは残置する。**マイグレーションがある版では適用前に `<dataset>@pre-mastodon-<版>` を取る（→ [chubo2 infra-mastodon.md](https://github.com/pooza/chubo2/blob/main/docs/infra-mastodon.md)）。**数日運用して問題が無ければ削除する**のは運用者の判断。
