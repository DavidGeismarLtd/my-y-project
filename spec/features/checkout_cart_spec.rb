require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'buy a Product', type: :feature, js: true do
  include_context 'features_context'
  let(:program) do
    create(
      :program,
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
      learning_item: program
    )
  end

  let(:locale) { :en }

  before do
    allow(SessionHasAvailableSeatsService).to receive(:call).and_return(nil)
  end

  it 'adds to cart  automatic_earliest_start_date_with_future_end_date_product product', wip: true do
    visit product_path(automatic_earliest_start_date_with_future_end_date_product.id, locale:)
    find('.add-to-cart').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
    find('#cart-items-count').click
    click_on 'Payer'

    expect(current_path).to eq('/sign_up')
  end

  it 'adds to cart a product with program in display_sessions_with_future_end_date_product mode' do
    visit product_path(display_sessions_with_future_end_date_product.id, locale:)
    find('button[data-target-id="select-session-modal"]').click
    find('.add-to-cart-selectable-session').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
  end
end
