require 'rails_helper'
require Rails.root.join('spec', 'contexts', 'account_with_enterprise_feature_context')
require Rails.root.join('spec', 'contexts', 'features', 'base_context')

RSpec.feature(
  'RiseUp::organization : sign_up',
  rise_up: true
) do
  include_context 'account_with_enterprise_feature_context'
  include_context 'features_base_context'

  let(:lms_type) { 'three_sixty_learning' }
  describe 'sign up organization' do
    let(:user) do
      create(
        :user,
        account:,
        password: 'password123',
        password_confirmation: 'password123'
      )
    end
    scenario 'organizations signs up' do
      visit new_organization_path
      fill_in 'organization_form_name', with: 'Nouvelle organization'
      fill_in 'organization_form_last_name', with: 'Lavard'
      fill_in 'organization_form_first_name', with: 'Remi'
      fill_in 'organization_form_email', with: 'remilavar@gmail.com'
      fill_in 'organization_form_password', with: '12345678s'
      click_button 'Créer un compte entreprise'

      expect(current_path).to eq('/')
      expect(page).to have_content('avoir créé un compte entreprise')
    end
  end
end
