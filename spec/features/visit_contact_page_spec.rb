require 'rails_helper'

RSpec.describe 'Visit contact page', type: :feature do
  context 'when I visit the contact page' do
    before do
      create_page('contact')
    end
    it 'displays a contact form' do
      visit '/contact'
      expect(page).to have_content 'Formulaire de contact'
    end
  end
end
