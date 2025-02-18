require 'rails_helper'
RSpec.shared_context 'rise_up/direct_buy_api_calls_context', shared_context: :metadata do
  before do
    allow(LearningManagementSystems::RiseUp::UpdateUserSuspendDateService).to receive(:call).and_return(true)
    allow(LearningManagementSystems::RiseUp::UpdateSeatsAvailabilityService).to receive(:call).and_return(true)
    allow(LearningManagementSystems::RiseUp::UpdateSessionsAvailabilityService).to receive(:call).and_return(true)
    allow_any_instance_of(RiseUp::Client).to receive(:create_user).and_return(OpenStruct.new(id: 'random-id',
                                                                                             email: 'random-email@gmail.com'))
    allow_any_instance_of(RiseUp::Client).to receive(:create_training_subscription).and_return(
      RiseUp::ApiResource::TrainingSubscription.new(
        id: 'random-id',
        name: 'random-name'
      )
    )
    allow_any_instance_of(RiseUp::Client).to receive(:create_session_group_subscription).and_return(
      RiseUp::ApiResource::SessionGroupSubscription.new(
        id: 'random-id',
        name: 'random-name'
      )
    )
    allow_any_instance_of(RiseUp::Client).to receive(:retrieve_users).and_return([OpenStruct.new(id: 'random-id',
                                                                                                 email: 'random-email@gmail.com')])
  end
end
