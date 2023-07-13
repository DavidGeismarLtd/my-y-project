require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'validations' do
    describe '#validate_recommended_products_publication_locales' do
      let(:account) do
        create(
          :account,
          :with_global_config,
          :with_default_currency_eur,
          :with_default_language_fr,
          :with_en_language
        )
      end
      let(:product_locale) { { en: true, fr: true }.to_json }
      let(:product) do
        create(
          :product,
          account:,
          publication_status: product_locale,
          yunoo_title_fr: 'Titre Français',
          yunoo_title_en: 'English Title',
          headline_fr: 'Accroche Français',
          headline_en: 'Headline Title',
          short_description_fr: 'Courte Description Fr',
          short_description_en: 'Short description EN',
          description_fr: 'Description FR',
          description_en: 'Description EN'
        )
      end

      context 'when a recommended product is published in the same locales' do
        let(:recommended_product) do
          create(
            :product,
            account:,
            publication_status: product_locale,
            yunoo_title_fr: 'Titre Français',
            yunoo_title_en: 'English Title',
            headline_fr: 'Accroche Français',
            headline_en: 'Headline Title',
            short_description_fr: 'Courte Description Fr',
            short_description_en: 'Short description EN',
            description_fr: 'Description FR',
            description_en: 'Description EN'
          )
        end

        before do
          product.recommended_products << recommended_product
        end

        it 'is valid' do
          expect(product).to be_valid
        end
      end

      context 'when a recommended product is not published in the same locales' do
        let(:recommended_product) do
          create(
            :product,
            account:,
            publication_status: { en: true, fr: false }.to_json,
            yunoo_title_fr: 'Titre Français',
            yunoo_title_en: 'English Title',
            headline_fr: 'Accroche Français',
            headline_en: 'Headline Title',
            short_description_fr: 'Courte Description Fr',
            short_description_en: 'Short description EN',
            description_fr: 'Description FR',
            description_en: 'Description EN'
          )
        end

        before do
          product.recommended_products << recommended_product
        end

        it 'is not valid' do
          expect(product).not_to be_valid
          expect(product.errors[:recommended_products]).to include("#{recommended_product.slug} is only published in #{recommended_product.published_in_langs} and cannot be used as recommendation")
        end
      end
    end
  end
end
