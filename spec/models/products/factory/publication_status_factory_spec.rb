require 'rails_helper'

RSpec.describe 'Product - Publication Status Factory', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en, :with_fr_language)
  end

  context 'when factory has trait published' do
    let(:product) { create(:product, :published, account:) }
    it 'is published in every language' do
      expect(product.publication_status).to eq({ 'en' => true, 'fr' => true })
    end
  end

  context 'when factory has trait draft' do
    let(:product) { create(:product, :draft, account:) }
    it 'is published in no language' do
      expect(product.publication_status).to eq({ 'en' => false, 'fr' => false })
    end
  end
end
