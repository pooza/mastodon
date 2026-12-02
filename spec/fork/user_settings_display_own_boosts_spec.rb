# frozen_string_literal: true

require 'rails_helper'

# 5.0 で上流は「自分のブーストを自分のホームに出す」を既定で切った。
# フォークは 4.7 までと同じく既定で出す（README「画面」）。
RSpec.describe UserSettings do
  it '自分のブーストを自分のホームに出すのが既定' do
    expect(described_class.new({})['display_own_boosts']).to be true
  end

  it '自分の投稿を自分のホームに出すのも既定のまま' do
    expect(described_class.new({})['display_own_posts']).to be true
  end

  it '設定の項目名に ja の訳がある' do
    I18n.with_locale(:ja) do
      expect(I18n.t('simple_form.labels.defaults.setting_display_own_boosts')).to eq '自分のブーストをホームに表示する'
      expect(I18n.t('simple_form.labels.defaults.setting_display_own_posts')).to eq '自分の投稿をホームに表示する'
    end
  end
end
