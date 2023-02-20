require 'rails_helper'
require_relative 'shared_context'

RSpec.describe LearningManagementSystems::Moodle::RegisterCustomerToLearningItemService do
  include_context 'lms_item_registration_shared_context'
  describe '.call' do
    let(:subject) do
      described_class.call(
        customer:,
        learning_item:,
        product:,
        payment_transaction: nil,
        organization_credit: nil
      )
    end
    context 'on success' do
      let(:account) { create(:account, :moodle) }
      let(:global_config) { create(:global_config, account:) }
      it 'updates the user' do
        # expect(LearningManagementSystems::Moodle::ClientService.call(global_config: global_config)).to be_a_kind_of(MoodleRb)
      end
    end
  end
end
