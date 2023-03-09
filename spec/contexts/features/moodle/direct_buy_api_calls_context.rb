require 'rails_helper'
RSpec.shared_context 'moodle/direct_buy_api_calls_context', shared_context: :metadata do
  before do
    # three sixty learning
    allow_any_instance_of(MoodleRb::Client).to receive(:users).and_return(double(search: nil,
                                                                                 create: { 'id' => 'some-moodle-user-id' }))
    allow_any_instance_of(MoodleRb::Client).to receive(:enrolments).and_return(double(create: nil))

    # allow_any_instance_of(Learning360::Client).to receive(:update_user).and_return(true)
    # allow_any_instance_of(Learning360::Client).to receive(:add_user_to_group).and_return(true)
  end
end
