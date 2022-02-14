require 'rails_helper'

RSpec.describe 'Direct Buy a program', type: :feature, vcr: { record: :new_episodes } do
  before { ActsAsTenant.current_tenant = account }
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
  let(:program) do
    create(
      :program,
      :published,
      :with_product,
      :with_future_start_date_sessions,
      session_subscription_mode: session_subscription_mode,
      account: account,
      author: author
    )
  end

  before do
    create_page('all', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-program.lvh.me'
    # allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  end

  # context 'sliding program' do
  #   let(:session_subscription_mode) { 'sliding' }
  #   context 'When the user is not signed up' do
  #     context 'on product page' do
  #       it 'asks the user to sign up and opens the stripe checkout' do
  #         allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  #         visit program_path(id: program.id)
  #         find('#buy-cta-desktop').click
  #         fill_signup
  #         fill_stripe_checkout
  #       end
  #     end
  #   end

  #   context 'When the user is signed in' do
  #     let(:user) { create(:user, account: account) }
  #     context 'on product page' do
  #       it 'does not ask for sign up' do
  #         visit user_session_path(subdomain: 'test-program')
  #         sign_in user
  #         visit program_path(subdomain: 'test-program', id: program.id)
  #         find('#buy-cta-desktop').click
  #         fill_stripe_checkout
  #       end
  #     end
  #   end

  #   context 'When the user is signed out' do
  #     let!(:user) do
  #       create(
  #         :user,
  #         account: account,
  #         password: 'this is secret',
  #         password_confirmation: 'this is secret'
  #       )
  #     end
  #     context 'on product page' do
  #       it 'ask for sign up' do
  #         visit program_path(subdomain: 'test-program', id: program.id)
  #         find('#buy-cta-desktop').click
  #         within 'div#devise-links' do
  #           click_on I18n.t('views.devise.shared.links.login')
  #         end
  #         expect(page).to have_content('Connexion')
  #         fill_in(I18n.t('views.devise.sessions.new.email'), with: user.email)
  #         fill_in(I18n.t('views.devise.sessions.new.password'), with: 'this is secret')
  #         click_button(I18n.t('views.devise.shared.links.login'))
  #         fill_stripe_checkout
  #       end
  #     end
  #   end
  # end

  # context 'unique program' do
  #   let(:session_subscription_mode) { 'unique' }
  #   context 'When the user is not signed up' do
  #     context 'on product page' do
  #       it 'opens the stripe checkout' do
  #         allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
  #         visit program_path(id: program.id)
  #         find('#buy-cta-desktop').click
  #         fill_signup
  #         fill_stripe_checkout
  #       end
  #     end
  #   end

  #   context 'When the user is signed in' do
  #     let(:user) { create(:user, account: account) }
  #     context 'on product page' do
  #       it 'does not ask for sign up' do
  #         visit user_session_path(subdomain: 'test-program')
  #         sign_in user
  #         visit program_path(subdomain: 'test-program', id: program.id)
  #         find('#buy-cta-desktop').click
  #         fill_stripe_checkout
  #       end
  #     end
  #   end

  #   context 'When the user is signed out' do
  #     let!(:user) do
  #       create(
  #         :user,
  #         account: account,
  #         password: 'this is secret',
  #         password_confirmation: 'this is secret'
  #       )
  #     end
  #     context 'on product page' do
  #       it 'ask for sign up' do
  #         visit program_path(subdomain: 'test-program', id: program.id)
  #         find('#buy-cta-desktop').click
  #         within 'div#devise-links' do
  #           click_on 'Se connecter'
  #         end
  #         expect(page).to have_content('Connexion')
  #         fill_in('Email', with: user.email)
  #         fill_in('Mot de passe', with: 'this is secret')
  #         click_button('Se connecter')
  #         fill_stripe_checkout
  #       end
  #     end
  #   end
  # end

  context 'selectable program' do
    let(:session_subscription_mode) { 'selectable' }
    # context 'When the user is not signed up' do
    #   context 'on product page' do
    #     it 'it asks the user to signup before opening the stripe checkout' do
    #       visit program_path(id: program.id)
    #       find('.select-session-open').click
    #       find('#select-session-submit-buy-now').click
    #       fill_signup
    #       fill_stripe_checkout
    #     end
    #   end
    # end

    context 'When the user is signed in' do
      let(:user) { create(:user, account: account) }
      context 'on product page' do
        it 'does not ask for sign up and opens the stripe checkout' do
          pending('fix')
          sign_in user
          visit program_path(subdomain: 'test-program', id: program.id)
          find('.select-session-open').click
          find('#select-session-submit-buy-now').click
          # fill_stripe_checkout
          # sign_out user
        end
      end
    end

    # context 'When the user is signed out' do
    #   let!(:user) do
    #     create(
    #       :user,
    #       account: account,
    #       password: 'this is secret',
    #       password_confirmation: 'this is secret'
    #     )
    #   end
    #   context 'on product page' do
    #     it 'ask for sign up' do
    #       visit program_path(subdomain: 'test-program', id: program.id)
    #       find('.select-session-open').click
    #       within 'div#devise-links' do
    #         click_on 'Se connecter'
    #       end
    #       expect(page).to have_content('Connexion')
    #       fill_in('Email', with: user.email)
    #       fill_in('Mot de passe', with: 'this is secret')
    #       click_button('Se connecter')
    #       fill_stripe_checkout
    #     end
    #   end
    # end
  end

  def fill_signup
    fill_in(I18n.t('views.devise.registrations.new.first_name'), with: 'Elon')
    fill_in(I18n.t('views.devise.registrations.new.last_name'), with: 'Musk')
    fill_in(I18n.t('views.devise.registrations.new.email'), with: 'elon@tesla.com')
    fill_in(I18n.t('views.devise.registrations.new.password'), with: 'spaceXrocks')
    fill_in(I18n.t('views.devise.registrations.new.password_confirmation'), with: 'spaceXrocks')
    click_button I18n.t('views.devise.registrations.new.create_account')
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
