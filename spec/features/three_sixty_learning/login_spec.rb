require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'basic_account_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.feature 'login functionality' do
  include_context 'basic_account_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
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

      expect(current_path).to eq('/fr')
      expect(page).to have_content('vous êtes bien connecté')
    end
  end
end
