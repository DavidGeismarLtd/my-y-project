require 'rails_helper'

RSpec.describe 'Language - LanguageRepository', type: :model do
  let(:account) { create(:account, subdomain: 'my_random_subdomain') }
  let(:program) { create(:program, account: account) }
  let(:subject) { Product.published_in_current_locale }
  let!(:product) do
    create(
      :product,
      publication_status: publication_status,
      learning_item: program,
      account: account
    )
  end
  describe '.published_in_current_locale' do
    context 'in french' do
      before do
        I18n.locale = :fr
      end
      context 'with 1 draft product in french' do
        let(:publication_status) { 'draft' }
        it 'does not return anything' do
          expect(subject).to be_empty
        end
      end
      context 'with 1 published product in french' do
        let(:publication_status) { 'published' }
        it 'returns the visible product' do
          expect(subject).to eq([product])
        end
      end

      context 'with 1 draft product in french but published in en' do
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
