require 'rails_helper'
require_relative 'shared_context'

RSpec.describe ForcedRevocationLinksController, type: :request do
  include_context 'requests_context'
  let(:organization) { create(:organization, :with_organization_owner, account:) }
  let(:forced_revocation_link) do
    create(:forced_revocation_link, :unfullfilled, account:, organization:, required_revocation_count: 1)
  end

  before do
    sign_in organization.organization_owner
  end

  describe 'GET #edit' do
    it 'returns http success' do
      get edit_forced_revocation_link_path(forced_revocation_link, locale: 'fr')
      expect(response).to have_http_status(:success)
    end
  end

  describe 'PUT #update' do
    context 'when registration ids are empty' do
      it 'redirects back with alert' do
        put forced_revocation_link_path(forced_revocation_link, locale: 'fr',
                                                                params: { forced_revocation_link: { registrations: [], id: forced_revocation_link.id } })
        expect(response).to redirect_to(edit_forced_revocation_link_path(forced_revocation_link, locale: 'fr'))
        expect(flash[:alert]).to eq(I18n.t('flash.forced_revocation_links.update.alert_empty'))
      end
    end

    context 'when registration ids are not empty' do
      let(:registration) do
        create(:registration, product: forced_revocation_link.product, organization: forced_revocation_link.organization,
                              account:)
      end

      it 'updates the forced_revocation_link and redirects to organization' do
        allow_any_instance_of(Registration).to receive(:remove_from_learning_item).and_return(true)
        put forced_revocation_link_path(forced_revocation_link, locale: 'fr'),
            params: { forced_revocation_link: { registrations: [registration.id], id: forced_revocation_link.id } }
        forced_revocation_link.reload
        expect(forced_revocation_link.status).to eq('fullfilled_by_manager')
        expect(forced_revocation_link.required_revocation_count).to eq(0)
        expect(response).to redirect_to(organization_path(forced_revocation_link.organization_id, locale: 'fr'))
        expect(flash[:success]).to eq(I18n.t('flash.forced_revocation_links.update.revocation_complete'))
      end
    end
  end
end
