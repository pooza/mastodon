# 上流の用語の台帳（#1004）

Mastodon の WebUI が機能を何と呼んでいるかを、版ごとに記録する。**上流の事実だけを書く**場所で、
フォーク・capsicum・モロヘイヤがそれをどう使うかの判断はそれぞれの側に置く
（capsicum は `docs/product-policy.md` の用語表、フォークの置換は
[spec/fork/terminology_guard_spec.rb](../spec/fork/terminology_guard_spec.rb)）。

⚠ **ja の訳が付くまでは 4.7 の用語を続投する。**英語から訳語を先回りして決めない — Crowdin で付く訳がずれると、
フォーク・capsicum・モロヘイヤの 3 か所で揃って言い直すことになる（beta.2 の「すき」が RC で「いいね」に変わった例がある）。

## 更新の仕方

```bash
.claude/skills/upstream-merge/scripts/terms-diff.py v4.7.5 v5.0.0          # 版どうしの全体差分
git fetch upstream
.claude/skills/upstream-merge/scripts/terms-diff.py v5.0.0 upstream/main --ledger   # 下の表のキーの訳が付いたか
```

- 版上げのたびに走らせる（[upstream-merge スキル](../.claude/skills/upstream-merge/SKILL.md)「用語ポリシーの再適用」）
- ⚠ Crowdin の ja は版と関係なく upstream main に入る。訳語待ちの行があるうちは main とも比べる
- 表の「状態」が変わったら、pooza/capsicum と pooza/mulukhiya-toot-proxy に知らせる
  （本文に `pooza/mastodon#1004` とこの台帳へのリンク）

状態: **確定** = ja の訳が付いた / **続投中** = 新しい呼び名に ja の訳がまだ無く、4.7 の ja を使い続けている / **不変** = 5.0 でも同じ

## 5.0（基準: v5.0.0 stable と upstream/main 230877f623・2026-12-05 確認、v5.0.1 で再確認・2026-12-11）

「5.0 の ja」に「main」とあるのは、v5.0.0 では未訳で、upstream main（Crowdin）にだけ訳があったもの。**5.0.1 でいずれも同じ訳で入った**（訳語の変化なし）。

| 機能 | 4.7 の ja | 4.7 のキー・en | 5.0 のキー・en | 5.0 の ja | 状態 |
|---|---|---|---|---|---|
| リスト | リスト | `column.lists` Lists | `column.custom_feeds` Custom Feeds / `account.menu.add_to_feed` Add to custom feed… / `tabs_bar.create_custom_feed` Create Feed | カスタムフィード / カスタムフィードに追加… / フィードの作成 | 確定 |
| 非公開の返信 | 非公開の返信 | `column.direct` Private mentions | `tab_bar.messages` Messages | メッセージ | 確定 |
| お気に入り | お気に入り | `status.favourite` Favorite | `status.like` Like / `navigation_bar.liked_posts` Liked Posts / `notification.like` | いいね / いいねした投稿 / {name}さんがあなたの投稿をいいねしました | 確定 |
| ブックマーク | ブックマーク | `status.bookmark` Bookmark | `status.save` Save post / `column.saved_posts` Saved Posts | 投稿を保存 / 保存した投稿 | 確定 |
| 代替テキスト | 代替テキスト | `alt_text_badge.title` Alt text | `alt_text_badge.title` Image description（同じキーで原文だけ変更） | 画像の説明 | 確定 |
| ログアウト | ログアウト | `confirmations.logout.confirm` Log out | `navigation_bar.sign_out` Sign Out / `confirmations.logout.confirm` Sign out | サインアウト | 確定 |
| ローカル / 連合タイムライン（まとめた呼び名） | — | — | `tabs_bar.public_feeds` Public Feeds | 公開フィード | 確定 |
| ローカルタイムライン | ローカルタイムライン | `column.community` Local timeline | `column.this_server` This Server | このサーバー（main） | 確定 |
| 連合タイムライン | 連合タイムライン | `column.public` Federated timeline | `column.other_servers` Other Servers | 他のサーバー（main） | 確定 |
| ブロック / ミュート（まとめた呼び名） | — | — | `navigation_bar.relationships` Relationships | つながり | 確定 |
| ブロックしたユーザー | ブロックしたユーザー | `navigation_bar.blocks` Blocked users | `navigation_bar.blocked` Blocked / `column.blocked_accounts` Blocked Accounts | ブロック中 / ブロック中のアカウント（main） | 確定 |
| ミュートしたユーザー | ミュートしたユーザー | `navigation_bar.mutes` Muted users | `navigation_bar.muted` Muted / `column.muted_accounts` Muted Accounts | ミュート中 / ミュート中のアカウント（main） | 確定 |
| ひかえめな公開（公開範囲） | ひかえめな公開 | `privacy.unlisted.short` Quiet public | `compose.privacy.unlisted` Public, hidden from search | — | 続投中 |
| フォロワー（公開範囲） | フォロワー | `privacy.private.short` Followers | `compose.privacy.followers` Followers (+ mentions) | — | 続投中 |
| 非公開の返信（公開範囲） | 非公開の返信 | `privacy.direct.short` Private mention | `privacy.message.short` Private | — | 続投中 |
| ブースト | ブースト | `status.reblog` Boost | `status.reblog` Boost | ブースト | 不変 |
| リアルタイムフィード | リアルタイムフィード | `column.firehose` Live feeds | `column.firehose` Live feeds | リアルタイムフィード | 不変 |
| ホーム | ホーム | `column.home` Home | `column.home` Home（WebUI）/ 設定の項目名だけ main feed（`simple_form.labels.defaults.setting_display_own_boosts`・`setting_display_own_posts`） | ホーム / 設定の 2 項目だけメインフィード（5.0.1） | 不変 |

- ⚠ **公開範囲の名前は 3 つとも未訳。**投稿画面の公開範囲の選択肢は 5.0 の新キーで、ja では英語が出る。
  `privacy.*.short`（4.7 の訳が残っている旧キー）は 4.7 と同じ「公開・ひかえめな公開・フォロワー・非公開の返信」
- ⚠ 5.0 でも旧キー（`column.lists` など）は ja.json に残っている。旧 UI の部品が残っているだけで、
  新 UI の画面に出るのは右側のキー。「5.0 の ja に旧キーの訳がある」ことを確定と読まない
- 固定された投稿（`column.pins`）は 5.0 でキーが消えた。移り先は未確認
- **フォークでの上書き**（上流の事実ではないが、共有先が取り違えないよう書いておく）:
  `column.this_server` は 3 インスタンスとも「このコミュニティ」（2026-11-27・
  [terminology_guard_spec.rb](../spec/fork/terminology_guard_spec.rb) がガード）。
  ローカルタイムラインの中身がデフォルトのハッシュタグの列なので「このサーバー」と合わないため
- **フォークでの上書き（続き）**: 自分のブースト・投稿の表示設定は「〜をホームに表示する」のまま（2026-12-11）。
  上流の ja で「メインフィード」が出るのはこの 2 キーだけで、カラム名など WebUI は「ホーム」なので揃えた。
  [user_settings_display_own_boosts_spec.rb](../spec/fork/user_settings_display_own_boosts_spec.rb) がガード。
  上流の ja が「ホーム」全体を改めたら見直す。capsicum へは 2026-12-11 に共有済み（モロヘイヤは影響なし）
- curesta の「投稿 → キュア！」「ブースト → リキュア！」は 5.0 の新しい訳（「投稿を保存」「いいねした投稿」など）にも掛かる
- 経過: beta.1 では新キーの ja が 0 件。beta.2 で一部に訳が付いた（「すきした投稿」など）が RC で変わったため、
  RC で訳が固まるまで状態を据え置いた（2026-11-20 判断）。stable は rc.2 と同じ訳だった

## 管理画面の用語（5.0）

WebUI ではなく Rails 側（`config/locales/*.yml`）の呼び名。モデレーター・管理者だけが見るので、
capsicum・モロヘイヤへの共有は不要（運用手順書で呼び名を合わせる程度）。

| 機能 | 4.7 の ja | 5.0 の en（キー） | 5.0 の ja | 確認 |
|---|---|---|---|---|
| プリセット警告文 | プリセット警告文（`admin.warning_presets.title`） | Moderation Canned Responses（同じキー）/ ナビは Canned Responses（`admin.warning_presets.navigation_title`） | —（原文の変更で ja の `title`・`edit_preset`・`empty` が消えた） | upstream/main cef11264b3・2026-11-25 |

- 上流 #41045 で改称し、ナビの位置も移った。#41092 で処分の種類（凍結・停止など）ごとに絞り込めるようになった
- 訳が付くまで、5.0 の画面では英語で出る
