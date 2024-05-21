require 'rails_helper'
require_relative 'shared_context'
RSpec.describe CategoriesController, type: :request do
  include_context 'requests_context'

  let!(:category) do
    create(
      :category,
      account:,
      name_fr: 'Informatique',
      description_fr: 'Tout sur les ordinateurs',
      name_en: 'Computer Science',
      description_en: 'Everything about computers'
    )
  end

  let(:author) do
    create(
      :author,
      account:
    )
  end

  let(:learning_item) do
    create(
      :three_sixty_learning_program,
      account:,
      author:
    )
  end

  let(:product) do
    create(
      :product,
      sessions_selection_mode: 'automatic_next_earliest_future_start_date',
      account:,
      learning_item:,
      publication_status: { fr: true, en: false }
    )
  end

  let!(:categories_product) do
    create(
      :categories_product,
      account:,
      product:,
      category:
    )
  end

  let(:fr_categories_url) { categories_url('fr', subdomain: 'subdomain', domain: 'lvh.me', port: 3000) }
  describe 'show' do
    context 'renders the categories' do
      it 'renders the category title' do
        get(fr_categories_url)
        expect(response.body).to include('Informatique')
      end
      it 'renders the category description' do
        get(fr_categories_url)
        expect(response.body).to include('Tout sur les ordinateurs')
      end
    end
  end
end
