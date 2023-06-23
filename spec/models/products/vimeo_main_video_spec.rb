require 'rails_helper'

RSpec.describe 'Product - :vimeo_main_video', type: :model do
  subject { product.vimeo_main_video }

  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr, :with_shop)
  end

  let(:product) do
    create(
      :product,
      learning_item: nil,
      default_price_with_tax_cents: 1000,
      account:,
      main_video:
    )
  end

  context 'without any main_video' do
    let(:main_video) { nil }
    it 'works' do
      expect(subject).to eq nil
    end
  end

  context 'with a youtube watch main_video' do
    let(:main_video) { 'https://www.youtube.com/watch/uo4-23nznRU' }
    it 'works' do
      expect(subject).to eq nil
    end
  end

  context 'with a youtube embed main_video' do
    let(:main_video) { 'https://www.youtube.com/embed/uo4-23nznRU' }
    it 'works' do
      expect(subject).to eq nil
    end
  end

  context 'with a vimeo watch main_video' do
    let(:main_video) { 'https://vimeo.com/653430917' }
    it 'works' do
      expect(subject).to eq 'https://player.vimeo.com/video/653430917'
    end

    context 'with any params' do
      let(:main_video) { 'https://vimeo.com/653430917?foo=bar&fee=stool' }
      it 'works' do
        expect(subject).to eq 'https://player.vimeo.com/video/653430917'
      end
    end
  end

  context 'with a vimeo embed main_video' do
    let(:main_video) { 'https://player.vimeo.com/video/653430917' }
    it 'works' do
      expect(subject).to eq main_video
    end

    context 'with any params' do
      let(:main_video) { 'https://player.vimeo.com/video/653430917?foo=bar&fee=stool' }
      it 'works' do
        expect(subject).to eq 'https://player.vimeo.com/video/653430917'
      end
    end
  end
end
