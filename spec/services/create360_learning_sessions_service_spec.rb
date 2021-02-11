require 'rails_helper'

RSpec.describe Create360LearningSessionsService do
  subject { Create360LearningSessionsService.call(program) }

  let(:program) { create(:program, :with_lms_data) }
  let(:date) { Date.new(2021, 0o1, 31) }

  it 'creates 2 sessions separated by 1 week', vcr: { record: :new_episodes } do
    Timecop.freeze(date) do
      expect { Create360LearningSessionsService.call(program: program) }.to change { Session.count }.from(0).to(1)
      expect(Session.last.lms_data['startDate']).to eq '2021-02-01T19:48:59.021Z'
    end

    Timecop.freeze(date + 30.minutes) do
      expect { Create360LearningSessionsService.call(program: program) }.to change { Session.count }.from(1).to(2)
      expect(Session.last.lms_data['startDate']).to eq '2021-02-08T19:48:59.000Z'
    end
  end
end
