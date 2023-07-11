require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'validations - compulsory_translatable_fields_for_published_locale' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en) }
    let(:product) do
      build(:product, account:, publication_status:,
                      headline_en:, yunoo_title_en:,
                      short_description_en:, description_en:)
    end

    let(:publication_status) { { 'en' => true } }
    let(:headline_en) { 'Test Headline' }
    let(:yunoo_title_en) { 'Test Yunoo Title' }
    let(:short_description_en) { 'Test Short Description' }
    let(:description_en) { 'Test Description' }
    before do
      I18n.locale = :en
    end
    context 'when a field is blank for a published locale' do
      let(:headline_en) { '' }

      it 'is not valid and produces an appropriate error message' do
        expect(product).not_to be_valid
        expect(product.errors.full_messages).to include("Headline can't be blank in en locale")
      end
    end

    context 'when all fields are present for a published locale' do
      it 'is valid' do
        expect(product).to be_valid
      end
    end
  end
end
