require 'rails_helper'

RSpec.describe 'Buy a Program', type: :feature, vcr: { record: :new_episodes } do
  let(:category) { create(:category) }
  let!(:program_page) { create(:page, name: 'program') }

  let(:program) { create(:program, :published, :with_product, category: category) }

  context 'When I\'m a user on product page' do
    it 'opens the stripe checkout' do
      visit program_path(id: program.id)
      find('#buy-cta-desktop').click
      expect(page).to have_content('Créer un compte')

      # Sign up form
      fill_in('Prénom', with: 'Elon')
      fill_in('Nom', with: 'Musk')
      fill_in('Email', with: 'elon@tesla.com')
      fill_in('Mot de passe', with: 'spaceXrocks')
      fill_in('Confirmation du mot de passe', with: 'spaceXrocks')
      check('Accepter les mentions légales')
      click_button 'Créer mon compte'
      fill_in('address[company_name]', with: 'Tesla')
      fill_in('address[line_1]', with: '1 xxx street')
      fill_in('address[zipcode]', with: '123456')
      fill_in('address[city]', with: 'SF')
      click_button 'Enregistrer mon adresse de facturation'

      # Stripe checkout
      sleep 1
      fill_in('cardNumber', with: '4242 4242 4242 4242')
      fill_in('cardExpiry', with: '1234')
      fill_in('cardCvc', with: '456')
      fill_in('billingName', with: 'Elon Musk')
      click_button
    end
  end
end
