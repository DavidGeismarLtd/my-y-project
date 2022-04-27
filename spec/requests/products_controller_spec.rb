require 'rails_helper'

RSpec.describe ProductsController, type: :request do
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

  let(:program) do
    create(
      :program,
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

  describe 'it renders a product', wip: true do
    it 'english slug points in en points to program' do
      get "http://app.lvh.me:3000/en/products/#{product.slug_en}"

      expect(response.body).to include(product.yunoo_title)
    end
    it 'french slug points to program' do
      get "http://app.lvh.me:3000/fr/products/#{product.slug_fr}"

      expect(response.body).to include(product.yunoo_title)
    end
    it 'when no slug defined yet id points to program' do
      get "http://app.lvh.me:3000/it/products/#{product.id}"
      expect(response.body).to include(product.yunoo_title_fr)
    end
  end
end
