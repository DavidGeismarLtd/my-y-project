require 'rails_helper'
require_relative 'shared_context'

RSpec.describe ForcedRevokationLinksController, type: :request do
  include_context 'requests_context'
  let(:organization) { create(:organization, account:, organization_owner_id: organization_owner.id) }
  let(:organization_owner) { create(:organization_owner, account:) }
  let(:forced_revokation_link) do
    create(:forced_revokation_link, :unfullfilled, account:, organization:, required_revokation_count: 1)
  end

  before do
    organization_owner.organization_id = organization.id
    organization_owner.save
    sign_in organization_owner
  end

  describe 'GET #edit' do
    it 'returns http success' do
      get edit_forced_revokation_link_path(forced_revokation_link, locale: 'fr')
      expect(response).to have_http_status(:success)
    end
  end

  describe 'PUT #update' do
    context 'when registration ids are empty' do
      it 'redirects back with alert' do
        put forced_revokation_link_path(forced_revokation_link, locale: 'fr')
        expect(response).to redirect_to(edit_forced_revokation_link_path(forced_revokation_link, locale: 'fr'))
        expect(flash[:alert]).to eq('You must select at least one registration to revoke.')
      end
    end

    context 'when registration ids are not empty' do
      let(:registration) do
        create(:registration, product: forced_revokation_link.product, organization: forced_revokation_link.organization,
                              account:)
      end

      it 'updates the forced_revokation_link and redirects to organization' do
        put forced_revokation_link_path(forced_revokation_link, locale: 'fr'),
            params: { registration_ids: [registration.id] }
        forced_revokation_link.reload
        expect(forced_revokation_link.status).to eq('fullfilled_by_manager')
        expect(forced_revokation_link.required_revokation_count).to eq(0)
        expect(response).to redirect_to(organization_path(forced_revokation_link.organization_id, locale: 'fr'))
        expect(flash[:notice]).to eq(I18n.t('flash.forced_revokation_links.update.notice'))
      end
    end
  end
end
