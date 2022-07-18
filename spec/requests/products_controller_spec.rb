require 'rails_helper'

RSpec.describe ProductsController, type: :request do
  before { ActsAsTenant.current_tenant = account }

  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_fr_language,
      :with_app_style,
      :with_shop,
      subdomain: 'app'
    )
  end
  let(:author) do
    create(
      :author,
      account: account
    )
  end

  let(:session_subscription_mode) { 'unique' }
  let(:program) do
    create(
      :program,
      account: account,
      author: author,
      session_subscription_mode: session_subscription_mode
    )
  end
  let!(:product) do
    create(
      :product,
      :published,
      learning_item: program,
      account: account,
      yunoo_title_en: 'English name',
      yunoo_title_fr: 'French name',
      description_fr: 'Description en français',
      goals_fr: 'Objectif en français',
      prerequisites_fr: 'Prérequis'
    )
  end

  before do
    create_page('all', account)
    create_page('catalogue', account)
  end

  let(:fr_product_url) { product_url('fr', product, subdomain: 'app', domain: 'lvh.me', port: 3000) }
  describe 'show' do
    context 'renders the page' do
      it 'renders the product yunoo title' do
        get(fr_product_url)
        expect(response.body).to include('French name')
      end

      it 'renders the product description' do
        get(fr_product_url)
        expect(response.body).to include('Objectif en français')
      end

      it 'renders the product goals' do
        get(fr_product_url)
        expect(response.body).to include('Description en français')
      end

      it 'renders the product prerequisites' do
        get(fr_product_url)
        expect(response.body).to include('Prérequis')
      end
    end
    context 'when product is a program' do
      context 'when program is in selectable mode' do
        let(:session_subscription_mode) { 'selectable' }
        it 'launches the Sessions::UpdateSessionsAvailabilityJob' do
          expect(Sessions::UpdateSessionsAvailabilityJob).to receive(:perform_later).with(
            program.id
          )
          get(fr_product_url)
        end
      end
      context 'when program is not in selectable mode' do
        it 'launches the Sessions::UpdateSessionsAvailabilityJob' do
          expect(Sessions::UpdateSessionsAvailabilityJob).not_to receive(:perform_later).with(
            program.id
          )
          get(fr_product_url)
        end
      end
    end
    context 'when product is a group' do
      it 'doesnt launch the Sessions::UpdateSessionsAvailabilityJob' do
        expect(Sessions::UpdateSessionsAvailabilityJob).not_to receive(:perform_later)
        get(fr_product_url)
      end
    end
  end
  #
  # describe 'index' do
  #   context 'In french' do
  #
  #   end
  # end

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
