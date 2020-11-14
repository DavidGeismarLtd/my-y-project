# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit program page', type: :feature do
  context 'when I visit the program page' do
    before(:each) do
      @program = create(:program)
      create(:product, item: @program)
      visit "/formations/#{@program.id}"
    end

    it 'displays the program price' do
      expect(page).to have_content @program.price_in_cents / 100
    end

    it 'displays the program description' do
      expect(page).to have_content @program.description
    end

    it 'displays the trainer of the program' do
      expect(page).to have_content @program.author.full_name
      expect(page).to have_content @program.author.bio
    end

    it 'has a buy CTA' do
      expect(page).to have_css('.btn', text: 'acheter')
    end

    it 'has a callback by expert CTA' do
      expect(page).to have_button('être rappelé par un expert formateur')
    end
  end
end
