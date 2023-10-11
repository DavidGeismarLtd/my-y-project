require 'rails_helper'

RSpec.describe 'Product - Translatable Factory', type: :model do
  let(:account) do
    create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en, :with_fr_language)
  end

  context 'without overriding defaults' do
    let(:product) { create(:product, publication_status: { fr: true, en: false }, account:) }
    it 'uses the defaults' do
      Mobility.with_locale(:fr) do
        expect(product.short_description).to eq('Short Description fr')
        expect(product.description).to eq('Description fr')
        expect(product.yunoo_title).to match(/^Formation \d+ - fr$/)
        expect(product.prerequisites).to eq('Prerequisites fr')
        expect(product.headline).to eq('Headline fr')
      end
    end
  end

  context 'Overriding defaults' do
    let(:product) do
      create(:product, publication_status: { fr: false, en: true }, account:, yunoo_title_en: 'Yunoo title override',
                       short_description_en: 'Short desc override', description_en: 'Description en override', prerequisites_en: 'Prerequisites en override', headline_en: 'Headline en override')
    end
    it 'uses the overrides' do
      Mobility.with_locale(:en) do
        expect(product.short_description).to eq('Short desc override')
        expect(product.description).to eq('Description en override')
        expect(product.yunoo_title).to eq('Yunoo title override')
        expect(product.prerequisites).to eq('Prerequisites en override')
        expect(product.headline).to eq('Headline en override')
      end
    end
  end
end
