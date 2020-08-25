require 'rails_helper'

RSpec.describe 'Buy a Training', type: :feature do
  let(:category) { create(:category) }
  let(:training) { create(:training, category: category) }
  context 'When I\'m a user on product page' do

    it 'opens the stripe checkout' do
      visit training_path(id: training.id)
      find('#checkout-button').click
    end
  end
end
