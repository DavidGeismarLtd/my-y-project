require 'rails_helper'

RSpec.describe ProductComponent, type: :component do
  let(:account) { create(:account, :with_default_currency_eur, :with_default_language_fr) }
  let(:author) do
    create(:author, account:, first_name: 'Marie', last_name: 'France', headline_fr: 'Ux Designer')
  end
  let(:product) do
    create(
      :product,
      account:,
      yunoo_title_fr: 'My product name',
      author:,
      short_description_fr: 'Ma description short',
      default_price_without_tax_cents: 49_000,
      publication_status: { fr: true }
    )
  end

  before do
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
    I18n.locale = :fr
  end

  context 'base' do
    before do
      render_inline(described_class.new(product:))
    end
    describe 'renders the product details' do
      it 'renders product yunoo title' do
        expect(page).to have_text 'My product name'
      end
      it 'renders product yunoo short description' do
        expect(page).to have_text 'Ma description short'
      end

      it 'renders the price by default' do
        expect(page).to have_text '49'
      end

      it 'renders the currency symbol' do
        expect(page).to have_text '€'
      end
    end

    describe 'renders the author details' do
      it 'renders the author full name' do
        expect(page).to have_text 'Marie France'
      end

      it 'renders the author headline' do
        expect(page).to have_text 'Ux Designer'
      end
    end
  end
end
