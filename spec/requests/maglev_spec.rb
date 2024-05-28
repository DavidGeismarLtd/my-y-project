require 'rails_helper'

RSpec.describe 'Maglev pages', type: :request, skip: 'Skipping all tests in this file for now' do
  pending 'Marking all tests as pending'

  let(:lms_type) { 'three_sixty_learning' }
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr,
      :with_en_language,
      :with_currency_usd,
      :with_shop,
      :with_app_style,
      lms_type:
    )
  end

  before do
    I18n.locale = :fr
    account.create_maglev_site(theme: 'classic')
  end

  describe 'Home page' do
    it 'redirects to the default locale' do
      get '/'
      expect(response).to redirect_to('/fr')
    end

    it 'renders the home page in the default locale (FR)' do
      get '/fr'
      expect(response).to have_http_status(:success)
      expect(response.body).to include("L'académie du Cloud")
    end

    it 'renders the home page in EN' do
      get '/en'
      expect(response).to have_http_status(:success)
      expect(response.body).to include('Cloud Academy')
    end
  end
end
