require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.feature 'sign up functionality' do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  before do
    create_page('catalogue', account)
  end

  scenario 'customer signs up' do
    visit new_user_registration_path
    fill_in 'user_first_name', with: 'John'
    fill_in 'user_last_name', with: 'Wick'
    fill_in 'user_email', with: 'john@wick.com'
    fill_in 'user_password', with: 'password123'
    click_button 'Créer mon compte'

    expect(current_path).to eq('/fr')
    expect(page).to have_content('Votre compte a bien été')
  end
end
