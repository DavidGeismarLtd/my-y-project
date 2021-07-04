# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit program page', type: :feature do
  context 'when I visit a published program with a product with upcoming sessions' do
    let(:account) do
      create(
        :account,
        :with_active_premium_plan,
        :with_website,
        :with_global_config,
        :with_app_style,
        subdomain: 'test-program'
      )
    end
    before(:each) do
      create(:page, name: 'program', account: account)
      @program = create(:program, :published, :with_future_start_date_sessions)
      product = build(:product, item: @program)
      product.save!
      ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
      Capybara.app_host = 'http://test-program.lvh.me'
      visit "/formations/#{@program.id}"
    end

    it 'displays the program price' do
      expect(page).to have_content @program.price
    end

    it 'displays the program description' do
      expect(page).to have_content @program.description
    end

    it 'displays the author of the program' do
      expect(page).to have_content @program.author.full_name
      expect(page).to have_content @program.author.bio
    end

    it 'has a buy CTA' do
      expect(page).to have_css('a.btn', text: 'ACHETER')
    end

    it 'has a callback by expert CTA' do
      expect(page).to have_button(I18n.t('views.programs.show.callback_cta'))
    end
  end

  context 'when I visit a draft program' do
    before(:each) do
      create(:page, name: 'program')
      category = create(:category, :masterclass)
      @program = create(:program, :draft, :with_future_start_date_sessions, category: category)
      product = build(:product, item: @program)
      allow(product).to receive(:create_sellsy_catalog_item) { '124356' }
      product.save!
    end

    it 'returns a 404' do
      visit "/formations/#{@program.id}"
      expect(page).to have_content('404')
    end
  end

  context 'when I visit an upcoming program with no upcoming date' do
    before(:each) do
      create(:page, name: 'program')
      category = create(:category, :masterclass)
      @program = create(:program, :upcoming, :with_future_start_date_sessions, category: category)
      product = build(:product, item: @program)
      allow(product).to receive(:create_sellsy_catalog_item) { '124356' }
      product.save!
      visit "/formations/#{@program.id}"
    end

    it 'has a À venir text' do
      expect(page).to have_content 'À VENIR'
    end
  end

  context 'when I visit an upcoming program with an upcoming date' do
    before(:each) do
      create(:page, name: 'program')
      category = create(:category, :masterclass)
      @program = create(:program, :upcoming, :with_future_start_date_sessions, category: category, upcoming_date: '12/12/2023')
      product = build(:product, item: @program)
      allow(product).to receive(:create_sellsy_catalog_item) { '124356' }
      product.save!
      visit "/formations/#{@program.id}"
    end

    it 'has a À venir text' do
      expect(page).to have_content 'À partir du 12/12/2023'
    end
  end

  context 'when I visit a program with no upcoming sessions' do
    before(:each) do
      create(:page, name: 'program')
      category = create(:category, :dpc)
      @program = create(:program, :published, category: category)
      product = build(:product, item: @program)
      allow(product).to receive(:create_sellsy_catalog_item) { '124356' }
      product.save!
      visit "/formations/#{@program.id}"
    end

    it 'has a À VENIR tag' do
      expect(page).to have_content 'À VENIR'
    end
  end
end
