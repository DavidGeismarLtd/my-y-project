require 'rails_helper'
require_relative 'shared_context'

RSpec.describe RegistrationsController, type: :request do
  include_context 'requests_context'
  let(:organization_owner) { create(:organization_owner, account:, organization:) }
  let(:organization) { create(:organization, account:, organization_owner:) }
  let(:registration) { create(:registration, organization:, account:) }

  before do
    sign_in organization_owner
  end

  describe 'POST #swap' do
    context 'when the user has authorization' do
      before do
        allow_any_instance_of(Registration).to receive(:swap!).and_return(true)
        allow_any_instance_of(RegistrationPolicy).to receive(:swap?).and_return(true)
      end

      it 'swaps the registration' do
        post swap_registration_path(registration)
        expect(response).to redirect_to(organization_path(organization, locale: I18n.locale))
        expect(flash[:notice]).to eq I18n.t('flash.registrations.swap')
      end
    end
  end
end
