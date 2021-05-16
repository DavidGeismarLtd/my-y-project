# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  let!(:account) do
    create(
      :account,
      :with_active_premium_plan,
      :with_website,
      :with_global_config,
      subdomain: 'test-program'
    )
  end

  before do
    create_page('all', account)
    ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
    Capybara.app_host = 'http://test-program.lvh.me'
  end

  context 'with published programs with no product' do
    it 'displays 0 programs' do
      create_list(
        :program,
        5,
        :published,
        account: account
      )
      visit '/formations'
      expect(page).to have_css('.small-card', count: 0)
    end
  end

  context 'with draft programs with product' do
    it 'displays 0 programs' do
      binding.pry
      create_list(
        :program,
        5,
        :draft,
        :with_product,
        account: account
      )
      visit '/formations'
      expect(page).to have_css('.small-card', count: 0)
    end
  end

  context 'with upcoming programs with product' do
    it 'displays 0 programs' do
      create_list(
        :program,
        5,
        :upcoming,
        :with_product,
        account: account
      )
      visit '/formations'
      expect(page).to have_css('.small-card', count: 5)
    end
  end

  context 'with published programs each with a product' do
    it 'displays 5 programs' do
      create_list(
        :program,
        5,
        :published,
        :with_product,
        account: account
      )
      visit '/formations'
      expect(page).to have_css('.small-card', count: 5)
      expect(page).to have_content('Formation 1')
      expect(page).to have_content('Formation 2')
      expect(page).to have_content('Formation 3')
      expect(page).to have_content('Formation 4')
      expect(page).to have_content('Formation 5')
    end
  end
  # end
end
