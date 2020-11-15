require 'rails_helper'

RSpec.describe 'Buy a Program', type: :feature do
  let(:category) { create(:category) }
  let(:program) { create(:program, :published, category: category) }
  context 'When I\'m a user on product page' do

    it 'opens the stripe checkout' do
      pending("this tests nothing, need to be written")
      visit program_path(id: program.id)
      find('#checkout-button').click
    end
  end
end
