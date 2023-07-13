# frozen_string_literal: true

require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'Visit catalog', type: :feature do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  context 'in french' do
    context 'with published products in french' do
      it 'displays 5 products' do
        create_list(
          :product,
          5,
          publication_status: { fr: true, en: false },
          sessions_selection_mode: 'automatic_next_earliest_future_start_date',
          account:
        )
        visit products_path('fr')
        expect(page).to have_css('.small-card', count: 5)
      end
    end

    context 'with draft products' do
      it 'displays 0 products' do
        create_list(
          :product,
          5,
          publication_status: { fr: false, en: false },
          account:
        )
        visit products_path('fr')
        expect(page).to have_css('.small-card', count: 0)
      end
    end

    context 'with 4 published products in french, 1 published in english' do
      let(:product_published_in_english) do
        create(
          :product,
          publication_status: { en: true, fr: false },
          account:
        )
      end
      before do
        create(:language, code: 'en')
        create(:accounts_language, account:, language: Language.find_by(code: 'en'))
        Mobility.with_locale(:en) do
          product_published_in_english.publication_status = {
            fr: false,
            en: true
          }
          product_published_in_english.save!
        end
      end
      it 'displays 4 products' do
        create_list(
          :product,
          4,
          :published,
          account:
        )
        visit products_path('fr')
        expect(page).to have_css('.small-card', count: 4)
      end

      context 'in english' do
        it 'displays 1 product' do
          visit products_path('en')
          expect(page).to have_css('.small-card', count: 1)
        end
      end
    end
  end
end
