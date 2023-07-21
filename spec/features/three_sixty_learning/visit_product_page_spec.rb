# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'Visit product page', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  let(:display_price_kind) { 'price_without_tax' }
  context 'when I visit a published product with a program with upcoming sessions' do
    let(:program) do
      create(
        :three_sixty_learning_program,
        :with_future_start_date_sessions,
        account:
      )
    end
    let(:product) do
      create(
        :product,
        display_price_kind:,
        sessions_selection_mode: 'automatic_next_earliest_future_start_date',
        learning_item: program,
        publication_status: { fr: true, en: true },
        account:
      )
    end
    before(:each) do
      create(:page, name: 'product', account:)
      visit "/products/#{product.id}"
    end

    context 'when display_price_kind is set to "price_without_tax"' do
      it 'displays the product price' do
        expect(page).to have_content humanized_money_with_symbol(money_price = Money.from_cents(
          product.default_price_without_tax, 'EUR'
        ).format)
      end
    end

    context 'when display_price_kind is set to "price_with_tax"' do
      let(:display_price_kind) { 'price_with_tax' }
      it 'displays the product price' do
        expect(page).to have_content humanized_money_with_symbol(Money.from_cents(product.default_price_with_tax,
                                                                                  'EUR').format)
      end
    end

    it 'displays the product description' do
      expect(page).to have_content product.description.first(450)
    end

    it 'displays the author of the product' do
      expect(page).to have_content product.author.full_name
      expect(page).to have_content product.author.bio
    end

    it 'has a buy CTA' do
      expect(page).to have_css('a.btn', text: I18n.t('views.programs.show.buy_now_cta').upcase)
    end

    it 'has a callback form CTA' do
      expect(page).to have_content(I18n.t('views.programs.show.callback_cta'))
    end
  end

  context 'when I visit a draft product in fr' do
    let(:program) do
      create(
        :three_sixty_learning_program,
        account:
      )
    end
    let(:product) do
      create(
        :product,
        publication_status: { fr: false, en: false },
        learning_item: program,
        sessions_selection_mode: 'automatic_next_earliest_future_start_date',
        account:
      )
    end

    it 'returns a 404' do
      expect do
        visit "/products/#{product.id}"
        expect(page).to have_content("Couldn't find program")
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  context 'when I visit a product with a program with no upcoming sessions' do
    let(:program) do
      create(
        :three_sixty_learning_program,
        account:
      )
    end
    let(:product) do
      create(
        :product,
        publication_status: { fr: true, en: true },
        sessions_selection_mode: 'automatic_next_earliest_future_start_date',
        learning_item: program,
        account:
      )
    end

    it 'has a upcoming tag' do
      visit "/products/#{product.id}"
      expect(page).to have_content I18n.t('views.programs.upcoming_tag').upcase
    end
  end
end
