require 'rails_helper'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::CreateUserService do
  let(:account) do
    create(:account, :three_sixty_learning)
  end
  let!(:global_config) do
    create(:global_config, account:)
  end
  let(:user) do
    create(:user, :customer, account:)
  end
  before do
    allow_any_instance_of(MoodleRb::Users).to receive(:create).and_return({
                                                                            id: 'moodle_id',
                                                                            first_name: 'David',
                                                                            last_name: 'Geismar'
                                                                          })

    described_class.call(
      user:
    )
  end

  describe '.call' do
    let(:account) { create(:account, :moodle) }
    let(:global_config) { create(:global_config, account:) }
    it 'updates the user' do
      expect(user.reload.lms_creation_status).to eq('success')
      expect(user.reload.lms_data).to eq({
        id: 'moodle_id',
        first_name: 'David',
        last_name: 'Geismar'
      }.as_json)
    end
  end
end
