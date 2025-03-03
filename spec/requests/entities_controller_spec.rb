require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'Entities', type: :request do
  include_context 'requests_context'
  describe 'GET /index' do
    let!(:entity) { create(:entity, account:) }
    let!(:product) { create(:product, :with_rise_up_training, publication_status: { fr: true }, account:) }
    let!(:entity_product) { create(:entities_product, entity: entity, product: product) }
    it 'returns http success' do
      get '/fr/entities'
      expect(response).to have_http_status(:success)
    end

    it 'returns entities with published products' do
      get '/fr/entities'
      expect(assigns(:entities)).to include(entity)
    end
  end

  describe 'GET /show' do
    let!(:entity) { create(:entity, account:) }

    it 'returns http success' do
      get "/fr/entities/#{entity.id}"
      expect(response).to have_http_status(:success)
    end

    it 'returns the requested entity' do
      get "/fr/entities/#{entity.id}"
      expect(assigns(:entity)).to eq(entity)
    end
  end
end
