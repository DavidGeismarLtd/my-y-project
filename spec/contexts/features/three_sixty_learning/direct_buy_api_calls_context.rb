require 'rails_helper'
RSpec.shared_context 'three_sixty_learning/direct_buy_api_calls_context', shared_context: :metadata do
  let(:lms_session) do
    OpenStruct.new(
      hasUserLimit: false
    )
  end
  before do
    allow(LearningManagementSystems::ThreeSixtyLearning::UpdateSeatsAvailabilityService).to receive(:call).and_return(true)
    allow(LearningManagementSystems::ThreeSixtyLearning::UpdateSessionsAvailabilityService).to receive(:call).and_return(true)
    allow_any_instance_of(Learning360::Client).to receive(:get_session).and_return(lms_session)
    allow_any_instance_of(Learning360::Client).to receive(:get_user).and_return(nil)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_session).and_return(true)
    allow_any_instance_of(Learning360::Client).to receive(:add_users_to_path_session).and_return(true)
    allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(true)
    allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(true)
  end
end
