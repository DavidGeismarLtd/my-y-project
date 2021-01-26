require 'rails_helper'

RSpec.describe CloseEndedRegistrationsService do
  describe '#call' do
    let!(:group) { create :group }
    let!(:program) { create :program, group: group }
    let!(:opened_ended_registrations) { create_list :registration, 2, :open, :ended, program: program }
    let!(:open_registration) { create :registration, :open, program: program }

    it 'closes ended registrations that are still open' do
      program = double("360_program", '_id': '123456789')
      allow(LMS_CLIENT).to receive(:retrieve_group_program_sessions).and_return([program])
      allow(LMS_CLIENT).to receive(:remove_user_from_session).and_return('user removed')

      expect { CloseEndedRegistrationsService.call }.to change { Registration.closed.count }.from(0).to(2)
    end
  end
end
