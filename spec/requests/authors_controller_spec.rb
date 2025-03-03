require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'Authors', type: :request do
  include_context 'requests_context'
  before do
    create_page('authors', account)
  end
  describe 'GET /index' do
    let!(:author) { create(:author, account:) }
    let!(:product) { create(:product, :with_rise_up_training, author:, publication_status: { fr: true }, account:) }

    it 'returns http success' do
      get '/fr/authors'
      expect(response).to have_http_status(:success)
    end

    it 'returns authors with published products' do
      get '/fr/authors'
      expect(assigns(:authors)).to include(author)
    end
  end

  describe 'GET /show' do
    let!(:author) { create(:author, account:) }

    it 'returns http success' do
      get "/fr/authors/#{author.id}"
      expect(response).to have_http_status(:success)
    end

    it 'returns the requested author' do
      get "/fr/authors/#{author.id}"
      expect(assigns(:author)).to eq(author)
    end
  end
end
