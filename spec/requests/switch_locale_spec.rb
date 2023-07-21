require 'rails_helper'
require_relative 'shared_context'
RSpec.describe 'switch locale logic', type: :request do
  include_context 'requests_context'
  let(:author) do
    create(:author, account:)
  end

  let!(:product) do
    create(
      :product,
      :published_in_fr_and_en,
      account:,
      yunoo_title_en: 'English name',
      yunoo_title_fr: 'French name'
    )
  end

  let(:current_url) do
    product.save(validate: false)
    "/en/products/#{product.slug}"
  end

  before do
    get("http://subdomain.lvh.me:3000/switch_locale/fr?current_path=#{current_url}")
  end

  it 'returns' do
    expect(response.status).to eq(302)
    follow_redirect!

    I18n.with_locale(:fr) do
      expect(request.path).to include("/products/#{product.slug}")
    end
  end
end
