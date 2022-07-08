require 'rails_helper'

RSpec.describe 'buy a Product', type: :feature, js: true do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_fr_language,
      :with_shop,
      subdomain: 'test-product'
    )
  end
  let!(:product_page) do
    create(
      :page,
      account: account,
      name: 'product'
    )
  end
  let!(:app_style) do
    create(
      :app_style,
      account: account
    )
  end
  let(:unique_program) do
    create(
      :program,
      :with_future_start_date_sessions,
      session_subscription_mode: 'unique',
      account: account
    )
  end
  let(:unique_product) do
    create(
      :product,
      :published,
      account: account,
      learning_item_id: unique_program.id,
      learning_item_type: 'Program'
    )
  end
  let(:unique_product) do
    create(
      :product,
      :published,
      account: account,
      learning_item_id: unique_program.id,
      learning_item_type: 'Program'
    )
  end
  let(:unique_product) do
    create(
      :product,
      :published,
      account: account,
      learning_item_id: unique_program.id,
      learning_item_type: 'Program'
    )
  end

  let(:selectable_program) do
    create(
      :program,
      :with_future_start_date_sessions,
      session_subscription_mode: 'selectable',
      account: account
    )
  end

  let(:selectable_product) do
    create(
      :product,
      :published,
      account: account,
      learning_item: selectable_program
    )
  end

  let(:locale) { :en }

  before do
    create_page('all', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-product.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  it 'adds to cart product with program in unique mode', wip: true do
    visit product_path(unique_product.id, locale: locale)
    find('.add-to-cart').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
    find('#cart-items-count').click
    click_on 'Payer'

    expect(current_path).to eq('/sign_up')
  end

  it 'adds to cart a product with program in selectable mode' do
    visit product_path(selectable_product.id, locale: locale)
    find('button[data-target-id="select-session-modal"]').click
    find('.add-to-cart-selectable-session').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
  end
end
