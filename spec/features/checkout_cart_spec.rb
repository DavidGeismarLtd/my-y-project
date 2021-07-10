require 'rails_helper'

RSpec.describe 'Buy a Program', type: :feature, vcr: { record: :new_episodes } do
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_shop,
      subdomain: 'test-program'
    )
  end
  let!(:program_page) do
    create(
      :page,
      account: account,
      name: 'program'
    )
  end
  let!(:app_style) do
    create(
      :app_style,
      account: account
    )
  end
  let(:author) do
    create(
      :author,
      account: account
    )
  end
  let(:unique_program) do
    create(
      :program,
      :published,
      :with_product,
      :with_future_start_date_sessions,
      session_subscription_mode: 'unique',
      account: account,
      author: author
    )
  end
  let(:sliding_program) do
    create(
      :program,
      :published,
      :with_product,
      :with_future_start_date_sessions,
      session_subscription_mode: 'sliding',
      account: account,
      author: author
    )
  end

  let(:selectable_program) do
    create(
      :program,
      :published,
      :with_product,
      :with_future_start_date_sessions,
      session_subscription_mode: 'selectable',
      account: account,
      author: author
    )
  end

  before do
    create_page('all', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-program.lvh.me'
    allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  it 'adds to cart a unique program' do
    visit program_path(id: unique_program.id)
    find('.add-to-cart').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
  end

  it 'adds to cart a sliding program' do
    visit program_path(id: sliding_program.id)
    find('.add-to-cart').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
  end

  it 'adds to cart a selectable program' do
    visit program_path(id: selectable_program.id)
    find('button[data-target-id="select-session-modal"]').click
    find('.add-to-cart-selectable-session').click
    tag = find(:css, '#cart-items-count')
    expect(tag).to have_text('1', wait: 3)
  end

  def fill_signup
    fill_in('Prénom', with: 'Elon')
    fill_in('Nom', with: 'Musk')
    fill_in('Email', with: 'elon@tesla.com')
    fill_in('Mot de passe (plus de 6 caractères)', with: 'spaceXrocks')
    fill_in('Confirmation du mot de passe', with: 'spaceXrocks')
    click_button 'Créer mon compte'
  end

  def fill_stripe_checkout
    sleep 5
    expect(page).to have_content('Payer par carte')
    fill_in('cardNumber', with: '4242424242424242')
    fill_in('cardExpiry', with: '1234')
    fill_in('cardCvc', with: '456')
    fill_in('billingName', with: 'Elon Musk')
    click_button
  end
end
