require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.describe 'buy a Product', type: :feature, js: true do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  let(:program) do
    create(
      :three_sixty_learning_program,
      :with_future_start_date_sessions,
      account:
    )
  end

  let(:automatic_earliest_start_date_with_future_end_date_product) do
    create(
      :product,
      :published,
      :automatic_earliest_start_date_with_future_end_date,
      account:,
      learning_item: program
    )
  end

  let(:display_sessions_with_future_end_date_product) do
    create(
      :product,
      :published,
      :display_sessions_with_future_end_date,
      account:,
      learning_item: program,
      allow_online_payment: true
    )
  end

  before do
    allow(SessionHasAvailableSeatsService).to receive(:call).and_return(true)
  end

  it 'adds to cart  automatic_earliest_start_date_with_future_end_date_product product', wip: true do
    visit product_path(automatic_earliest_start_date_with_future_end_date_product.id, locale: 'fr')
    find('.btn-primary', text: 'AJOUTER AU PANIER', match: :first).click
    tag = find('#cart-items-count')
    expect(tag).to have_text('1')
  end

  it 'adds to cart a product with program in display_sessions_with_future_end_date_product mode' do
    visit product_path(display_sessions_with_future_end_date_product.id, locale: 'fr')
    find('.btn-primary', text: 'CHOISIR UNE SESSION', match: :first).click
    find('.btn-primary', text: 'AJOUTER AU PANIER', match: :first).click
    tag = find('#cart-items-count')
    expect(tag).to have_text('1')
  end
end
