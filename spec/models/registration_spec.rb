require 'rails_helper'

RSpec.describe type: :model do
  describe 'Scopes' do
    let(:category) { create :category }
    let(:program) { create :program, category: category }
    let(:session) { create :session, program: program }
    let!(:closed_registration) { create :registration, :closed, program: program, session: session }
    let!(:open_registration) { create :registration, :open, program: program, session: session }
    let!(:open_ended_registration) { create :registration, :open, :ended, program: program, session: session }
    let!(:closed_ended_registration) { create :registration, :closed, :ended, program: program, session: session }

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
