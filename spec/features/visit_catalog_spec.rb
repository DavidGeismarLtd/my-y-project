# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  context 'when I visit the catalog page' do
    before do
      allow_any_instance_of(Product).to receive(:create_sellsy_catalog_item).and_return("123")
      category = create(:category)
      create_list(:program, 5, :published, :with_product, category: category)
    end

    it 'displays 5 programs' do
      visit '/formations'
      expect(page).to have_content('Formation 1')
      expect(page).to have_content('Formation 2')
      expect(page).to have_content('Formation 3')
      expect(page).to have_content('Formation 4')
      expect(page).to have_content('Formation 5')
    end
  end
end
