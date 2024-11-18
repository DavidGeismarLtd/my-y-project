# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'Visit catalog', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  context 'in french' do
    # context 'with published products not in catalog' do
    #   it 'displays 0 products' do
    #     create_list(
    #       :product,
    #       5,
    #       publication_status: { fr: true, en: false },
    #       sessions_selection_mode: 'automatic_next_earliest_future_start_date',
    #       account:
    #     )
    #     visit catalog_path('fr', account.default_catalog)
    #     expect(page).to have_css('.small-card', count: 0)
    #   end
    # end

    context 'with draft products in catalog' do
      it 'displays 0 products' do
        create_list(
          :product,
          5,
          publication_status: { fr: false, en: false },
          catalogs: [account.default_catalog],
          account:
        )
        visit catalog_path('fr', account.default_catalog)
        expect(page).to have_css('.small-card', count: 0)
      end
    end

    context 'with 4 published products in catalog in french, 1 published in catalog in english' do
      before do
        create(
          :product,
          publication_status: { en: true, fr: false },
          account:,
          catalogs: [account.default_catalog]
        )
        create_list(
          :product,
          4,
          :published,
          publication_status: { en: false, fr: true },
          account:,
          catalogs: [account.default_catalog]
        )
      end

      it 'displays 4 products' do
        visit catalog_path('fr', account.default_catalog)
        expect(page).to have_css('.small-card', count: 4)
      end

      # context 'in english' do
      #   it 'displays 1 product' do
      #     visit catalog_path('en', account.default_catalog)
      #     expect(page).to have_css('.small-card', count: 1)
      #   end
      # end
    end
  end
end
