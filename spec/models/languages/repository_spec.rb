require 'rails_helper'

RSpec.describe 'Language - LanguageRepository', type: :model do
  let(:account) do
    create(:account, :with_default_language_fr, :with_en_language, :with_default_currency_eur,
           subdomain: 'my_random_subdomain')
  end
  let(:subject) { Language.in_published_products('fr') }
  let!(:product) do
    create(
      :product,
      publication_status:,
      account:
    )
  end

  let!(:languages_product) do
    create(:languages_product, language: Language.find_by_code('fr'), product:)
  end
  describe '.in_published_products' do
    context 'in french' do
      before do
        I18n.locale = :fr
      end
      context 'with 1 draft product in french available in french' do
        let(:publication_status) { { fr: false, en: false } }
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
      context 'with 1 published product in french available in french' do
        let(:publication_status) { { fr: true, en: false } }
        it 'returns the visible language' do
          expect(subject).to eq([Language.find_by_code('fr')])
        end
      end

      context 'with 1 draft product in french, published in en, available in french' do
        let(:publication_status) { { fr: false, en: true } }
        let!(:product) do
          create(
            :product,
            publication_status:,
            account:,
            publication_status: {
              'en' => true,
              'fr' => false
            }
          )
        end
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
    end
  end
end
