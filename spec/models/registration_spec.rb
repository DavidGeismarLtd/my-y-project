require 'rails_helper'

RSpec.describe type: :model do
  describe 'Scopes' do
    let(:program) { create :program }
    let!(:closed_registration) { create :registration, :closed, program: program }
    let!(:open_registration) { create :registration, :open, program: program }
    let!(:open_ended_registration) { create :registration, :open, :ended, program: program }
    let!(:closed_ended_registration) { create :registration, :closed, :ended, program: program }

    it 'returns opened registrations' do
      expect(Registration.open).to eq [open_registration, open_ended_registration]
    end

    it 'returns ended registrations' do
      expect(Registration.ended).to eq [open_ended_registration, closed_ended_registration]
    end

    it 'returns open ended registrations' do
      expect(Registration.ended.open).to eq [open_ended_registration]
    end
  end
end
