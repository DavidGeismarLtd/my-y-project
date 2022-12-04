require 'rails_helper'
require_relative 'shared_context'

RSpec.feature 'sign up functionality' do
  include_context 'features_context'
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

    expect(current_path).to eq('/')
    expect(page).to have_content('Votre compte a bien été')
  end
end
