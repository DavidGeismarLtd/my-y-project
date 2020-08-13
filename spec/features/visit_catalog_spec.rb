require 'rails_helper'

RSpec.describe 'Visit catalog', type: :feature do
  context 'when I visit the catalog page' do
    before  do
      training01 = create(:training, title: 'Formation01')
      training02 = create(:training, title: 'Formation02')
      training03 = create(:training, title: 'Formation03')
    end

    it 'displays 3 trainings' do
      visit '/formations'
      expect(page).to have_content('Formation01')
      expect(page).to have_content('Formation02')
      expect(page).to have_content('Formation03')
    end
  end
end
