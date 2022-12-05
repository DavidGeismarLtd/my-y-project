require 'rails_helper'
require_relative 'shared_context'

RSpec.feature 'login functionality' do
  include_context 'features_context'
  before do
    create_page('catalogue', account)
  end

  describe 'customer logging in' do
    let(:user) do
      create(
        :user,
        account:,
        password: 'password123',
        password_confirmation: 'password123'
      )
    end
    scenario 'customer signs up' do
      visit new_user_session_path
      fill_in 'user_email', with: user.email
      fill_in 'user_password', with: 'password123'
      click_button 'Se connecter'

      expect(current_path).to eq('/')
      expect(page).to have_content('vous êtes bien connecté')
    end
  end
end
