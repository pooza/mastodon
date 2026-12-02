# frozen_string_literal: true

require 'rails_helper'

# #1024 — 5.0 で URL の切り出しが UTS #58 に替わり、空白を挟まずに続く日本語の文まで
# リンクになった。フォークでは全角の句読点・括弧で打ち切る。かな・漢字のパスは 5.0 のまま通す。
RSpec.describe Extractor do
  let(:compose_url_regex) { 'app/javascript/mastodon/features/compose/util/url_regex.ts' }

  def urls(text)
    described_class.extract_urls_with_indices(text).map { |entity| entity[:url] }
  end

  it '読点の後に続く文を URL に含めない' do
    expect(urls('https://youtu.be/abc?si=x、次')).to eq ['https://youtu.be/abc?si=x']
  end

  it '「」・（）・。で打ち切る' do
    expect(urls('https://example.com/「括弧」')).to eq ['https://example.com/']
    expect(urls('（https://example.com/a）です')).to eq ['https://example.com/a']
    expect(urls('https://example.com/a。次の文')).to eq ['https://example.com/a']
  end

  it 'かな・漢字・中黒のパスはそのまま通す' do
    expect(urls('https://ja.wikipedia.org/wiki/プリキュア')).to eq ['https://ja.wikipedia.org/wiki/プリキュア']
    expect(urls('https://ja.wikipedia.org/wiki/プリキュア・オールスターズ')).to eq ['https://ja.wikipedia.org/wiki/プリキュア・オールスターズ']
  end

  it 'indices は元の文字列の位置を指す' do
    text = 'みて https://example.com/a、次'
    entity = described_class.extract_urls_with_indices(text).first
    expect(text[entity[:indices].first...entity[:indices].last]).to eq 'https://example.com/a'
  end

  it '投稿欄（url_regex.ts）と同じ範囲で打ち切る' do
    ts = Rails.root.join(compose_url_regex).read
    ts_class = ts[%r{CJK_URL_TERMINATORS =\s*/(\[[^\]]+\])/g}, 1]
    expect(ts_class).to eq described_class::CJK_URL_TERMINATORS.source
  end

  it '本文の HTML でもリンクが読点の前で終わる' do
    html = TextFormatter.new('https://example.com/a、次').to_s
    expect(html).to include('href="https://example.com/a"')
    expect(html).to include('、次')
  end
end
