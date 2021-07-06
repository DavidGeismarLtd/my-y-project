# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit program page', type: :feature do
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

  let(:author) do
    create(
      :author,
      account: account
    )
  end

  context 'when I visit a published program with a product with upcoming sessions' do
    before(:each) do
      create_page('all', account)
      create(:page, name: 'program', account: account)
      @program = create(:program, :published, :with_future_start_date_sessions, author: author, account: account)
      product = build(:product, item: @program)
      product.save!
      ENV['PLATFORM_SUBDOMAINS'] = 'app, www'
      Capybara.app_host = 'http://test-program.lvh.me'
      visit "/programs/#{@program.id}"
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
      create_page('all', account)
      create(:page, name: 'program')
      @program = create(:program, :draft, :with_future_start_date_sessions, author: author, account: account)
      product = build(:product, item: @program)
      product.save!
    end

    it 'returns a 404' do
      visit "/programs/#{@program.id}"
      expect(page).to have_content('404')
    end
  end

  context 'when I visit an upcoming program with no upcoming date' do
    before(:each) do
      create_page('all', account)
      create(:page, name: 'program')
      @program = create(:program, :upcoming, :with_future_start_date_sessions, author: author, account: account)
      product = build(:product, item: @program)
      product.save!
      visit "/programs/#{@program.id}"
    end

    it 'has a À venir text' do
      expect(page).to have_content 'À VENIR'
    end
  end

  context 'when I visit an upcoming program with an upcoming date' do
    before(:each) do
      create_page('all', account)
      create(:page, name: 'program')
      @program = create(:program, :upcoming, :with_future_start_date_sessions, upcoming_date: '12/12/2023', author: author, account: account)
      product = build(:product, item: @program)
      product.save!
      visit "/programs/#{@program.id}"
    end

    it 'has a À venir text' do
      expect(page).to have_content 'À partir du 12/12/2023'
    end
  end

  context 'when I visit a program with no upcoming sessions' do
    before(:each) do
      create_page('all', account)
      create(:page, name: 'program')
      @program = create(:program, :published, account: account, author: author)
      product = build(:product, item: @program)
      product.save!
      visit "/programs/#{@program.id}"
    end

    it 'has a À VENIR tag' do
      expect(page).to have_content 'À VENIR'
    end
  end
end
