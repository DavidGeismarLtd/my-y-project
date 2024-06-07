# spec/requests/catalogs_spec.rb
require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'Catalogs', type: :request do
  include_context 'requests_context'
  let!(:public_catalog) { create(:catalog, public: true, account:) }
  let!(:private_catalog) { create(:catalog, public: false, account:) }

  describe 'GET /catalogs/:id' do
    context 'when the catalog is public' do
      it 'allows access without authentication' do
        get catalog_path('fr', public_catalog)
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(public_catalog.name)
      end
    end

    context 'when the catalog is private' do
      context 'when the user is not authenticated' do
        it 'redirects to the login page' do
          get catalog_path('fr', private_catalog)
          expect(response).to redirect_to(new_user_session_path)
        end
      end

      context 'when the user is authenticated' do
        let(:user) { create(:user, account:) }

        before do
          sign_in user
        end

        # it "allows access" do
        #   get catalog_path('fr', private_catalog)
        #   expect(response).to have_http_status(:ok)
        #   expect(response.body).to include(private_catalog.name)
        # end

        it 'authorizes the user' do
          expect_any_instance_of(CatalogPolicy).to receive(:show?).and_return(true)
          get catalog_path('fr', private_catalog)
        end
      end
    end
  end
end
