require 'rails_helper'
RSpec.shared_context 'rise_up/direct_buy_api_calls_context', shared_context: :metadata do
  # let(:lms_session) do
  #   OpenStruct.new(
  #     hasUserLimit: false
  #   )
  # end
  before do
    # three sixty learning
    # allow_any_instance_of(RiseUp::Client).to receive(:get_session).and_return(lms_session)
    allow_any_instance_of(RiseUp::Client).to receive(:create_user).and_return(OpenStruct.new(id: 'random-id',
                                                                                             email: 'random-email@gmail.com'))
    allow_any_instance_of(RiseUp::Client).to receive(:create_training_subscription).and_return(true)
    allow_any_instance_of(RiseUp::Client).to receive(:create_session_group_subscription).and_return(true)
    allow_any_instance_of(RiseUp::Client).to receive(:retrieve_users).and_return([OpenStruct.new(id: 'random-id',
                                                                                                 email: 'random-email@gmail.com')])
    # allow_any_instance_of(RiseUp::Client).to receive(:add_user_to_group).and_return(true)
  end
end
