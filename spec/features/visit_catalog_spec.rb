# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  let!(:account) do
    create(
      :account,
      :with_global_config,
      :with_active_premium_plan,
      :with_app_style,
      :with_fr_language,
      :with_en_language,
      :with_shop,
      subdomain: 'test-product'
    )
  end

  let(:learning_item) do
    create(
      :program,
      account: account
    )
  end

  before do
    ActsAsTenant.current_tenant = account

    create_page('all', account)
    create_page('catalogue', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-product.lvh.me'
  end

  context 'in french' do
    context 'with published products in french' do
      it 'displays 5 products' do
        create_list(
          :product,
          5,
          :published,
          learning_item: learning_item,
          account: account
        )
        visit products_path('fr')
        expect(page).to have_css('.small-card', count: 5)
      end
    end

    context 'with draft products' do
      it 'displays 0 products' do
        create_list(
          :product,
          5,
          :draft,
          learning_item: learning_item,
          account: account
        )
        visit products_path('fr')
        expect(page).to have_css('.small-card', count: 0)
      end
    end

    context 'with 4 published products in french, 1 published in english' do
      let(:product_published_in_english) do
        create(
          :product,
          learning_item: learning_item,
          account: account
        )
      end
      before do
        product_published_in_english.publication_status_fr = 'draft'
        product_published_in_english.publication_status_en = 'published'
        product_published_in_english.save!
      end
      it 'displays 4 products' do
        create_list(
          :product,
          4,
          :published,
          learning_item: learning_item,
          account: account
        )
        visit products_path('fr')
        expect(page).to have_css('.small-card', count: 4)
      end

      context 'in english' do
        it 'displays 1 product' do
          visit products_path('en')
          expect(page).to have_css('.small-card', count: 1)
        end
      end
    end
  end
  # end
end
