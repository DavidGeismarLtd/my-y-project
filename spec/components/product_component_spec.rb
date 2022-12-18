require 'rails_helper'

RSpec.describe ProductComponent, type: :component do
  let(:account) { create(:account) }
  let(:author) do
    create(:author, account:, first_name: 'Marie', last_name: 'France', headline_fr: 'Ux Designer')
  end
  let(:learning_item) { create(:program, account:, author:) }
  let(:product) do
    create(:product, learning_item:, account:, yunoo_title_fr: 'My product name',
                     short_description_fr: 'Ma description short', price_without_tax_cents: 49_000)
  end

  before do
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
  context 'with_organization' do
    let(:organization) { create(:organization, account:, name: 'Mon organization') }
    it 'renders organization name' do
      render_inline(described_class.new(organization:, product:))
      expect(page).to have_text 'Mon organization'
    end
  end

  context 'without price' do
    before do
      render_inline(described_class.new(product:, show_price: false))
    end
    it 'doesnt renders the price' do
      expect(page).not_to have_text '49'
    end
  end
end
