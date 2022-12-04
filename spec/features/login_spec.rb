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

      fill_in 'Email', with: user.email
      fill_in 'Password', with: 'password123'
      click_button 'Login'

      expect(current_path).to eq('/')
      expect(page).to have_content('Signed in successfully.')
    end
  end
end
