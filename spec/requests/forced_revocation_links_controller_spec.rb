require 'rails_helper'
require_relative 'shared_context'

RSpec.describe ForcedRevocationLinksController, type: :request do
  include_context 'requests_context'
  let(:organization) { create(:organization, account:, organization_owner_id: organization_owner.id) }
  let(:organization_owner) { create(:organization_owner, account:) }
  let(:forced_revocation_link) do
    create(:forced_revocation_link, :unfullfilled, account:, organization:, required_revocation_count: 1)
  end

  before do
    organization_owner.organization_id = organization.id
    organization_owner.save
    sign_in organization_owner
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
        put forced_revocation_link_path(forced_revocation_link, locale: 'fr')
        expect(response).to redirect_to(edit_forced_revocation_link_path(forced_revocation_link, locale: 'fr'))
        expect(flash[:alert]).to eq('You must select at least one registration to revoke.')
      end
    end

    context 'when registration ids are not empty' do
      let(:registration) do
        create(:registration, product: forced_revocation_link.product, organization: forced_revocation_link.organization,
                              account:)
      end

      it 'updates the forced_revocation_link and redirects to organization' do
        put forced_revocation_link_path(forced_revocation_link, locale: 'fr'),
            params: { registration_ids: [registration.id] }
        forced_revocation_link.reload
        expect(forced_revocation_link.status).to eq('fullfilled_by_manager')
        expect(forced_revocation_link.required_revocation_count).to eq(0)
        expect(response).to redirect_to(organization_path(forced_revocation_link.organization_id, locale: 'fr'))
        expect(flash[:notice]).to eq(I18n.t('flash.forced_revocation_links.update.notice'))
      end
    end
  end
end
