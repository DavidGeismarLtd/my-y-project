# frozen_string_literal: true

require 'rails_helper'
RSpec.describe 'Submit contact form', type: :feature,
                                      vcr: { cassette_name: 'submit_contact_form', record: :new_episodes } do
  context 'when I submit the contact form' do
    let(:account) do
      create(
        :account,
        :with_active_premium_plan,
        :with_global_config,
        :with_app_style,
        :with_shop,
        subdomain: 'test-program'
      )
    end
    before do
      create_page('all', account)
      create_page('contact', account)
      ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
      Capybara.app_host = 'http://test-program.lvh.me'
    end
    it 'displays a success flash message' do
      pending 'account with website is not supported anymore'
      visit '/contact'
      within('#desktop-contact-form') do
        fill_in 'Nom de famille*', with: 'Musk'
        fill_in 'Prénom*', with: 'Elon'
        fill_in 'Email*', with: 'elon@musk.com'
        fill_in 'Message*', with: 'Développer un partenariat avec yunoo sur mars'

        click_on 'Envoyer le message'
      end
      expect(page).to have_content('Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement')
    end
  end
end
