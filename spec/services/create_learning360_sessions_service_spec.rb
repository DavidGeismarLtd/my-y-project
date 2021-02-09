require 'rails_helper'

RSpec.describe Create360LearningSessionsService, type: :service do
  describe 'happy path' do
    subject do
      Create360LearningSessionsService.call(program: program)
    end

    def sessions_count
      Session.count
    end

    let(:program) { create(:program, :with_lms_data) }

    context 'no other sessions' do
      it 'creates a session in db', vcr: { record: :new_episodes } do
        expect { subject }.to change { sessions_count }.from(0).to(1)
      end
    end
  end
end
