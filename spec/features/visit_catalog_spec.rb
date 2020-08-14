require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  context 'when I visit the catalog page' do
    before  do
      category = create(:category)
      create_list(:training, 5, category: category)
    end

    it 'displays 5 trainings' do
      visit '/formations'
      expect(page).to have_content('Formation 1')
      expect(page).to have_content('Formation 2')
      expect(page).to have_content('Formation 3')
      expect(page).to have_content('Formation 4')
      expect(page).to have_content('Formation 5')
    end
  end
end
