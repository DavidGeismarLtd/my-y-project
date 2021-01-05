require 'rails_helper'

RSpec.describe CloseEndedRegistrationsService do
  describe '#call' do
    let!(:program) { create :program }
    let!(:opened_ended_registrations) { create_list :registration, 2, :open, :ended, program: program }
    let!(:open_registration) { create :registration, :open, program: program }

    it 'closes ended registrations that are still open' do
      expect { CloseEndedRegistrationsService.call }.to change { Registration.closed.count }.from(0).to(2)
    end
  end
end
