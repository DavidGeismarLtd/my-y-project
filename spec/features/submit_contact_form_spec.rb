# frozen_string_literal: true

require 'rails_helper'
RSpec.describe 'Submit contact form', type: :feature,
                                      vcr: { cassette_name: 'submit_contact_form', record: :new_episodes } do
  context 'when I submit the contact form' do
    before do
      create_page('contact')
    end
    it 'displays a success flash message' do
      visit '/contact'
      within('#desktop-contact-form') do
        fill_in 'Nom de la société*', with: 'SpaceX'
        fill_in 'Nom de famille*', with: 'Musk'
        fill_in 'Prénom*', with: 'Elon'
        fill_in 'Email*', with: 'elon@musk.com'
        fill_in 'Message*', with: 'Développer un partenariat avec ecommerce-premium sur mars'

        click_on 'Envoyer le message'
      end
      expect(page).to have_content('Votre message a bien été envoyé à notre équipe, nous reviendrons vers vous rapidement')
    end
  end
end
