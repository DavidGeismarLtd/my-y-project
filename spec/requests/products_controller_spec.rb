require 'rails_helper'
require_relative 'shared_context'
RSpec.describe ProductsController, type: :request do
  include_context 'requests_context'
  let(:author) do
    create(
      :author,
      account:
    )
  end
  let(:learning_item) { nil }

  let(:sessions_selection_mode) { nil }

  let!(:product) do
    create(
      :product,
      :published,
      learning_item:,
      sessions_selection_mode:,
      account:,
      publication_status_fr: 'published',
      publication_status_en: 'published',
      publication_status_it: 'published',
      yunoo_title_en: 'English name',
      yunoo_title_fr: 'French name',
      description_fr: 'Description en français',
      goals_fr: 'Objectif en français',
      prerequisites_fr: 'Prérequis'
    )
  end

  let(:fr_product_url) { product_url('fr', product, subdomain: 'subdomain', domain: 'lvh.me', port: 3000) }
  describe 'show' do
    context 'renders the page' do
      it 'renders the product yunoo title' do
        get(fr_product_url)
        expect(response.body).to include('French name')
      end

      it 'renders the product description' do
        get(fr_product_url)
        expect(response.body).to include('Objectif en français')
      end

      it 'renders the product goals' do
        get(fr_product_url)
        expect(response.body).to include('Description en français')
      end

      it 'renders the product prerequisites' do
        get(fr_product_url)
        expect(response.body).to include('Prérequis')
      end
    end
    context 'when product learning_item has available sessions' do
      let(:learning_item) do
        create(
          :three_sixty_learning_program,
          :with_future_start_date_sessions,
          account:,
          author:
        )
      end
      let(:sessions_selection_mode) { 'automatic_next_earliest_future_start_date' }
      it 'launches the Sessions::UpdateSessionsAvailabilityJob' do
        expect(Sessions::UpdateSessionsAvailabilityJob).to receive(:perform_later).with(
          learning_item.id,
          account.id
        )
        get(fr_product_url)
      end
    end
    context 'when product learning_item is a group' do
      let(:learning_item) do
        create(:three_sixty_learning_group, account:)
      end
      it 'doesnt launch the Sessions::UpdateSessionsAvailabilityJob' do
        expect(Sessions::UpdateSessionsAvailabilityJob).not_to receive(:perform_later)
        get(fr_product_url)
      end
    end
  end

  describe 'search' do
    context 'without search params' do
      it 'renders the search page' do
        get(search_products_url('fr'))
        expect(response.body).to include('résultat')
      end
    end
  end

  context 'with english locale url and english product slug' do
    before do
      create(:language, code: 'en')
      create(:accounts_language, account:, language: Language.find_by(code: 'en'))
    end
    it 'english slug points in en points to english product' do
      get "http://subdomain.lvh.me:3000/en/products/#{product.slug_en}"

      expect(response.body).to include(product.yunoo_title)
    end
    it 'french slug points to french product' do
      get "http://subdomain.lvh.me:3000/fr/products/#{product.slug_fr}"

      expect(response.body).to include(product.yunoo_title)
    end
    # it 'when no slug defined yet id points to program' do
    #   get "http://subdomain.lvh.me:3000/it/products/#{product.id}"
    #   expect(response.body).to include(product.yunoo_title_fr)
    # end
  end
end
