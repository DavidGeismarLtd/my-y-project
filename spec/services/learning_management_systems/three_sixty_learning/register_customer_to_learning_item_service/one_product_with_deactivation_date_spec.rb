require 'rails_helper'
require_relative 'shared_context'

RSpec.describe LearningManagementSystems::ThreeSixtyLearning::RegisterCustomerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    context 'learning_item is a group' do
      let(:learning_item) { create(:group, account:) }
      it 'creates a new registration' do
        expect_any_instance_of(Learning360::Client).to receive(:update_user).with('random_360_id',
                                                                                  { toDeactivateAt: (Date.today + 30.days).strftime('%Y-%m-%d') })
        subject
      end
    end
  end
end
