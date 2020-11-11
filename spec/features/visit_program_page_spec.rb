# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit program page', type: :feature do
  context 'when I visit the program page' do
    before(:all) do
      @program = create(:program)
      create(:product, item: @program)
    end
    before(:each) do
      visit "/formations/#{@program.id}"
    end

    it 'displays the program price' do
      expect(page).to have_css('.hidden', visible: :hidden, text: @program.price_in_cents / 100)
    end

    it 'displays the program description' do
      expect(page).to have_content @program.description
    end

    it 'displays the trainer of the program' do
      expect(page).to have_content @program.author.full_name
      expect(page).to have_content @program.author.bio
    end

    it 'has a buy CTA' do
      expect(page).to have_css('.btn', visible: :hidden, text: 'acheter')
    end

    it 'has a callback by expert CTA' do
      expect(page).to have_button('être rappelé par un expert formateur')
    end
  end
end
