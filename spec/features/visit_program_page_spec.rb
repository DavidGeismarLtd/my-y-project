# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit program page', type: :feature do
  before { ActsAsTenant.current_tenant = account }
  let(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_global_config,
      :with_app_style,
      :with_shop,
      subdomain: 'test-program'
    )
  end

  let(:author) do
    create(:author, account: account)
  end

  context 'when I visit a published prodyct with a program with upcoming sessions' do
    let(:program) do
      create(
        :program,
        :with_future_start_date_sessions,
        account: account,
        author: author
      )
    end
    before(:each) do
      create_page('all', account)
      create(:page, name: 'product', account: account)
      @product = create(
        :product,
        :published,
        learning_item: program,
        account: account
      )
      ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
      Capybara.app_host = 'http://test-product.lvh.me'
      visit "/products/#{@product.id}"
    end

    it 'displays the product price' do
      expect(page).to have_content humanized_money_with_symbol(@product.price)
    end

    it 'displays the program description' do
      expect(page).to have_content @product.learning_item.description
    end

    it 'displays the author of the product.learning_item' do
      expect(page).to have_content @product.learning_item.author.full_name
      expect(page).to have_content @product.learning_item.author.bio
    end

    it 'has a buy CTA' do
      expect(page).to have_css('a.btn', text: I18n.t('views.programs.show.buy_now_cta').upcase)
    end

    it 'has a callback form CTA' do
      expect(page).to have_content(I18n.t('views.programs.show.callback_cta'))
    end
  end

  context 'when I visit a draft product' do
    let(:program) do
      create(
        :program,
        account: account,
        author: author
      )
    end
    before(:each) do
      create_page('all', account)
      create(:page, name: 'product')
      @product = create(
        :product,
        :draft,
        learning_item: program,
        account: account
      )
    end

    it 'returns a 404' do
      expect do
        visit "/products/#{@product.id}"

        expect(page).to have_content("Couldn't find program")
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  context 'when I visit a product with a program no upcoming sessions' do
    let(:program) do
      create(
        :program,
        :selectable,
        :with_future_start_date_sessions,
        account: account,
        author: author
      )
    end
    before(:each) do
      create_page('all', account)
      create(:page, name: 'product')
      @product = create(
        :product,
        :published,
        learning_item: program,
        account: account
      )
      visit "/products/#{@product.id}"
    end

    it 'has a upcoming tag' do
      expect(page).to have_content I18n.t('views.programs.upcoming_tag').upcase
    end
  end
end
