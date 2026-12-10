# frozen_string_literal: true

require 'rails_helper'

# #1030 — 5.0 の新 UI へ移植したフォーク改変の巻き戻り検知ガード（#988・#989・#991）。
#
# どれも本家のファイルへの差し込みは数行だけで、上流の版上げのマージで静かに消えても
# 画面が壊れるわけではない（項目が 1 つ減るだけ）ので、平常時は誰も気づかない。
# JS のビルドや画面を通さずに確かめられるよう、差し込みの行を静的に見る。
#
# ⚠ このファイルは 3 ブランチで同一に保つ（どの改変も bshockdon から派生へ流れる共通のもの）。
#
RSpec.describe '新 UI へ移植したフォーク改変のガード (#1030)' do # rubocop:disable RSpec/DescribeClass
  def source(*path)
    Rails.root.join('app', 'javascript', 'mastodon', *path).read
  end

  describe '投稿メニュー（#988・components/status/hooks.ts）' do
    let(:hooks) { source('components', 'status', 'hooks.ts') }

    it '自分の投稿のメニューに「削除してタグづけ」があり、モロヘイヤのタグづけ画面を開く' do
      expect(hooks).to include("tagging: { id: 'status.tagging'")
      expect(hooks).to include('intl.formatMessage(menuMessages.tagging)')
      expect(hooks).to include("window.open(`/mulukhiya/app/status/${statusId}`, 'mulukhiya-tagging')")
    end

    it '「編集」をメニューに出していない' do
      expect(hooks).to_not match(/onStatusInteraction\(\s*'edit'\s*\)/)
      expect(hooks).to_not include('intl.formatMessage(menuMessages.edit)')
    end
  end

  describe '実況タグセット（#989）' do
    it '投稿欄（features/compose/form.tsx）にタグセットのボタンを置いている' do
      form = source('features', 'compose', 'form.tsx')
      expect(form).to include("import { TagsetButton } from './components/tagset';")
      expect(form).to include('<TagsetButton />')
    end

    it 'タグセットの部品がモロヘイヤの番組表を読んでいる' do
      tagset = source('features', 'compose', 'components', 'tagset.tsx')
      expect(tagset).to include('/mulukhiya/api/program')
    end
  end

  describe 'ナビのリンク（#991）' do
    it 'ナビ（features/navigation_panel/index.tsx）に links.json の区画を差し込んでいる' do
      nav = source('features', 'navigation_panel', 'index.tsx')
      expect(nav).to include("import { ForkLinkSections } from './fork_links';")
      expect(nav).to include('<ForkLinkSections />')
    end

    it '区画の部品が /links.json を読んでいる' do
      fork_links = source('features', 'navigation_panel', 'fork_links.tsx')
      expect(fork_links).to include('/links.json')
    end
  end

  describe 'Wrapstodon のナビ項目（#1038）' do
    it 'ナビ（features/navigation_panel/index.tsx）に Wrapstodon の項目を置いている' do
      nav = source('features', 'navigation_panel', 'index.tsx')
      expect(nav).to include("import { AnnualReportNavItem } from '@/mastodon/features/annual_report/nav_item';")
      expect(nav).to include('<AnnualReportNavItem />')
    end

    it '項目が新ナビの NavigationLink で描かれ、年間まとめのモーダルを開く' do
      nav_item = source('features', 'annual_report', 'nav_item.tsx')
      expect(nav_item).to include('<NavigationLink')
      expect(nav_item).to include("modalType: 'ANNUAL_REPORT'")
    end
  end
end
