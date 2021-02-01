# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit program page', type: :feature do
  context 'when I visit the program page' do
    before(:each) do
      create(:page, name: 'program')
      category = create(:category, :dpc)
      @program = create(:program, :published, :with_future_sessions, category: category)
      product = build(:product, item: @program)
      allow(product).to receive(:create_sellsy_catalog_item) { '124356' }
      product.save!
      visit "/formations/#{@program.id}"
    end

    it 'displays the program price' do
      expect(page).to have_content @program.price_in_euros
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
      expect(page).to have_button('se faire rappeler')
    end
  end
end
