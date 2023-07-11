require 'rails_helper'

RSpec.describe Product, type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en, :with_fr_language)
  end
  let(:product) { build(:product, publication_status:, account:) }

  context 'when publication_status is not a hash' do
    let(:publication_status) { 'not a hash' }

    it 'adds an error' do
      product.valid?
      expect(product.errors[:publication_status]).to include('must be a valid JSON hash')
    end
  end

  context 'when publication_status contains a non-boolean value' do
    let(:publication_status) { { 'en' => 'not boolean' } }

    it 'adds an error' do
      product.valid?
      expect(product.errors[:publication_status]).to include('value for en must be true or false')
    end
  end

  context 'when publication_status contains an invalid language code' do
    let(:publication_status) { { 'invalid' => true } }

    it 'adds an error' do
      product.valid?
      expect(product.errors[:publication_status]).to include('invalid is not a valid language code')
    end
  end
end
