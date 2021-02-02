# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  before do
    allow_any_instance_of(Product).to receive(:create_sellsy_catalog_item).and_return('123')
  end
  context 'with published programs with no product' do
    it 'displays 0 programs' do
      create_list(:program, 5, :published, category: create(:category))
      visit '/formations'
      expect(page).to have_css('.small-card', count: 0)
    end
  end

  context 'with draft programs with product' do
    it 'displays 0 programs' do
      create_list(:program, 5, :draft, :with_product, category: create(:category))
      visit '/formations'
      expect(page).to have_css('.small-card', count: 0)
    end
  end

  context 'with upcoming programs with product' do
    it 'displays 0 programs' do
      create_list(:program, 5, :upcoming, :with_product, category: create(:category))
      visit '/formations'
      expect(page).to have_css('.small-card', count: 5)
    end
  end

  context 'with published programs each with a product' do
    it 'displays 5 programs' do
      create_list(:program, 5, :published, :with_product, category: create(:category))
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
