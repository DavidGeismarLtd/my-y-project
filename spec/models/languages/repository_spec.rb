require 'rails_helper'

RSpec.describe 'Language - LanguageRepository', type: :model do
  let(:account) { create(:account, subdomain: 'my_random_subdomain') }
  let(:program) { create(:program, account: account) }
  let(:subject) { Language.in_published_products('fr') }
  let!(:product) do
    create(
      :product,
      publication_status: publication_status,
      learning_item: program,
      account: account
    )
  end
  let(:language) do
    create(:language, :fr)
  end
  let!(:languages_product) do
    create(:languages_product, language: language, product: product)
  end
  describe '.in_published_products' do
    context 'in french' do
      before do
        I18n.locale = :fr
      end
      context 'with 1 draft product in french available in french' do
        let(:publication_status) { 'draft' }
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
      context 'with 1 published product in french available in french' do
        let(:publication_status) { 'published' }
        it 'returns the visible language' do
          expect(subject).to eq([language])
        end
      end

      context 'with 1 draft product in french, published in en, available in french' do
        let(:publication_status) { 'draft' }
        let!(:product) do
          create(
            :product,
            publication_status: publication_status,
            learning_item: program,
            account: account,
            publication_status_fr: 'draft',
            publication_status_en: 'published'
          )
        end
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
    end
  end
end
