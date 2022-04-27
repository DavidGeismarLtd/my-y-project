require 'rails_helper'

RSpec.describe 'switch locale logic', type: :request do
  before { ActsAsTenant.current_tenant = account }

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_app_style,
      :with_shop,
      subdomain: 'app'
    )
  end

  let(:author) do
    create(:author)
  end
  let(:program) do
    create(
      :program,
      author: author,
      account: account
    )
  end
  let!(:product) do
    create(
      :product,
      :published,
      learning_item: program,
      account: account,
      yunoo_title_en: 'English name',
      yunoo_title_fr: 'French name'
    )
  end

  before do
    create_page('all', account)
    create_page('catalogue', account)
  end

  let(:current_url) do
    I18n.with_locale(:en) do
      product.save!

      URI.escape("/en/products/#{product.slug}")
    end
  end

  let(:path) do
    "http://app.lvh.me:3000/switch_locale/fr?current_path=#{current_url}"
  end

  before do
    get(path)
  end

  it 'returns' do
    expect(response.status).to eq(302)
    follow_redirect!

    I18n.with_locale(:fr) do
      expect(request.path).to include("/products/#{product.slug}")
    end
  end
end
