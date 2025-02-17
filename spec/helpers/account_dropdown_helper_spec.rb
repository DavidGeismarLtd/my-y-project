# spec/helpers/account_dropdown_helper_spec.rb
require 'rails_helper'

RSpec.describe AccountDropdownHelper, type: :helper do
  describe '#account_items' do
    let(:profile_path) { '/profile' }
    let(:destroy_user_session_path) { '/logout' }
    let(:new_user_session_path) { '/login' }
    let(:sign_up_path) { '/sign_up' }
    let(:signup_enabled) { true }

    before do
      allow(helper).to receive(:main_app).and_return(double(
                                                       profile_path:,
                                                       destroy_user_session_path:,
                                                       new_user_session_path:
                                                     ))
      allow(helper).to receive(:sign_up_path).and_return(sign_up_path)
      allow(I18n).to receive(:t).with('menu.profile').and_return('Profile')
      allow(I18n).to receive(:t).with('menu.logout').and_return('Logout')
      allow(I18n).to receive(:t).with('menu.login').and_return('Login')
      allow(I18n).to receive(:t).with('menu.sign_up').and_return('Sign Up')
      assign(:catalog, double('Catalog', signup_enabled?: signup_enabled))
    end

    context 'when user is present and is a customer' do
      let(:current_user) { double('User', present?: true, customer?: true, organization_manager?: false) }

      before do
        allow(helper).to receive(:current_user).and_return(current_user)
      end

      it 'includes profile and logout items' do
        expect(helper.account_items).to eq([
                                             { name: 'Profile', path: profile_path, method: :get },
                                             { name: 'Logout', path: destroy_user_session_path, method: :delete, turbo: false }
                                           ])
      end
    end

    context 'when user is present and is an organization manager' do
      let(:current_user) { double('User', present?: true, customer?: false, organization_manager?: true) }

      before do
        allow(helper).to receive(:current_user).and_return(current_user)
      end

      it 'includes profile and logout items' do
        expect(helper.account_items).to eq([
                                             { name: 'Profile', path: profile_path, method: :get },
                                             { name: 'Logout', path: destroy_user_session_path, method: :delete, turbo: false }
                                           ])
      end
    end

    context 'when user is present and is neither a customer nor an organization manager' do
      let(:current_user) { double('User', present?: true, customer?: false, organization_manager?: false) }

      before do
        allow(helper).to receive(:current_user).and_return(current_user)
      end

      it 'includes only the logout item' do
        expect(helper.account_items).to eq([
                                             { name: 'Logout', path: destroy_user_session_path, method: :delete, turbo: false }
                                           ])
      end
    end

    context 'when user is not present and sign ups are enabled' do
      let(:current_user) { nil }
      let(:current_tenant) { double('Tenant') }

      before do
        allow(helper).to receive(:current_user).and_return(current_user)
        allow(helper).to receive(:current_tenant).and_return(current_tenant)
      end

      it 'includes login and sign up items' do
        expect(helper.account_items).to eq([
                                             { name: 'Login', path: new_user_session_path },
                                             { name: 'Sign Up', path: sign_up_path }
                                           ])
      end
    end

    context 'when user is not present and sign ups are disabled' do
      let(:current_user) { nil }
      let(:current_tenant) { double('Tenant') }
      let(:signup_enabled) { false }

      before do
        allow(helper).to receive(:current_user).and_return(current_user)
        allow(helper).to receive(:current_tenant).and_return(current_tenant)
      end

      it 'returns an empty array' do
        expect(helper.account_items).to be_empty
      end
    end
  end
end
