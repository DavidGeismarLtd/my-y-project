# frozen_string_literal: true

require 'rails_helper'
describe FilterProductsService do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
  let(:skill_one) { create(:skill, account:, yunoo_name: 'mon premier skill') }
  let(:skill_two) { create(:skill, account:, yunoo_name: 'deuxieme skill') }
  let(:french) { Language.find_by(code: 'fr') }
  let(:english) { create(:language, code: 'en') }
  let(:french_product) { create(:product, :published, account:) }
  let(:english_product) { create(:product, :published, account:) }
  let(:skill_one_english_product) { create(:product, :published, account:) }
  let(:skill_one_product) { create(:product, :published, account:) }
  let(:skill_two_product) { create(:product, :published, account:) }

  before(:each) do
    # clear cache
    Rails.cache.clear
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    create(:products_skill, product: skill_one_product, skill: skill_one)
    create(:products_skill, product: skill_two_product, skill: skill_two)
    create(:products_skill, product: skill_one_english_product, skill: skill_one)
    create(:languages_product, language: english, product: skill_one_english_product)
    create(:languages_product, language: french, product: french_product)
    create(:languages_product, language: english, product: english_product)
  end
  # create products with different skills and available languages
  context 'search for a skill should render all products with that skill' do
    xit 'returns all visible products with that skill' do
      expect(described_class.call({ skill_ids: [skill_one.slug] }))
        .to have_attributes(size: 2)
        .and(include(skill_one_product, skill_one_english_product))
    end
  end

  context 'search for two skills should render all products with skill 1 or skill 2' do
    xit 'returns all products with skill 1 or 2' do
      filtered_products = described_class.call({ skill_ids: [skill_one.slug, skill_two.slug] })
      expect(filtered_products.count).to eq(3)
    end
  end

  context 'search for one skill and one language should render all products with skill 1 and language 1' do
    xit 'returns products with language and skill' do
      filtered_products = described_class.call(
        { skill_ids: [skill_one.slug], language_ids: [english.slug] }
      )
      expect(
        filtered_products.count
      ).to eq(1)
    end
  end

  context 'search for two languages should render all languages available in language 1 or language 2' do
    xit 'returns correct products' do
      filtered_products = described_class.call({ language_ids: [french.slug, english.slug] })
      expect(
        filtered_products.count
      ).to eq(3)
    end
  end
end
