require 'rails_helper'

RSpec.describe Product, type: :model do
  describe 'after_save' do
    context 'when publication_status changes' do
      let(:account) do
        create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_en, :with_fr_language)
      end
      let(:product) do
        create(
          :product,
          account:,
          publication_status: { 'en' => false, 'fr' => false },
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
      it 'updates is_published based on publication_status' do
        # Initially, the product is not published
        expect(product.is_published).to be false

        # If publication_status is updated with any language as true, is_published should be true
        product.update(publication_status: { 'en' => true, 'fr' => false })
        expect(product.reload.is_published).to be true

        # If publication_status is updated with all languages as false, is_published should be false
        product.update(publication_status: { 'en' => false, 'fr' => false })
        expect(product.reload.is_published).to be false
      end
    end
  end
end
