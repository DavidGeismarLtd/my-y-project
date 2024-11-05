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
      visit new_user_session_path(locale: 'fr')
      fill_in 'user[email]', with: user.email
      fill_in 'user[password]', with: 'password123'
      find('input[type="submit"]').click

      expect(current_path).to eq('/fr')
      expect(page).to have_content(I18n.t('devise.sessions.user.signed_in'))
    end
  end
end
