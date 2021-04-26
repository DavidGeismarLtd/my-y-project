require 'rails_helper'

RSpec.describe 'Buy a Program', type: :feature, vcr: { record: :new_episodes } do
  let(:account) { create(:account, :with_active_premium_plan, subdomain: 'test-program') }
  let(:global_config) { create(:global_config, account: account) }
  let!(:program_page) { create(:page, account: account, name: 'program') }
  let(:author) { create(:author, account: account) }
  let(:program) do
    create(
      :program,
      :published,
      :with_product,
      :with_future_sessions,
      account: account,
      author: author
    )
  end

  before do
    allow_any_instance_of(ApplicationHelper).to receive(:site_config).and_return(global_config)
  end

  context 'When the user is not signed up' do
    context 'on product page' do
      it 'opens the stripe checkout' do
        Capybara.app_host = 'http://test-program.lvh.me'
        visit program_path(id: program.id)
        find('#buy-cta-desktop').click
        binding.pry
        expect(page).to have_content('Créer un compte')
        binding.pry
        fill_signup
        binding.pry
        fill_stripe_checkout
      end
    end
  end

  context 'When the user is signed in' do
    let(:user) { create(:user) }
    context 'on product page' do
      it 'does not ask for sign up' do
        login_as user
        visit program_path(id: program.id)
        find('#buy-cta-desktop').click

        fill_billing_address
        fill_stripe_checkout
      end
    end
  end

  context 'When the user is signed out' do
    let!(:user) { create(:user, password: 'this is secret', password_confirmation: 'this is secret') }
    context 'on product page' do
      it 'ask for sign up' do
        visit program_path(id: program.id)
        find('#buy-cta-desktop').click
        within 'div#devise-links' do
          click_on 'Se connecter'
        end
        expect(page).to have_content('Connexion')
        fill_in('Email', with: user.email)
        fill_in('Mot de passe', with: 'this is secret')
        click_button('Se connecter')
        fill_billing_address
        fill_stripe_checkout
      end
    end
  end

  def fill_signup
    fill_in('Prénom', with: 'Elon')
    fill_in('Nom', with: 'Musk')
    fill_in('Email', with: 'elon@tesla.com')
    fill_in('Mot de passe (plus de 6 caractères)', with: 'spaceXrocks')
    fill_in('Confirmation du mot de passe', with: 'spaceXrocks')
    check('Acceptez les conditions générale et la politique de confindentialité')
    click_button 'Créer mon compte'
  end

  def fill_billing_address
    fill_in('address[company_name]', with: 'Tesla')
    fill_in('address[line_1]', with: '1 xxx street')
    fill_in('address[zipcode]', with: '123456')
    fill_in('address[city]', with: 'SF')
    click_button 'Enregistrer mon adresse de facturation'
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
