require 'rails_helper'
# TODO
# RSpec.describe LearningManagementSystems::ThreeSixtyLearning::AddCustomFieldToUserdo
#   let(:account) do
#     create(:account, :three_sixty_learning, :with_global_config)
#   end
#   let(:user) do
#     create(:user, :customer, account:, lms_id: lms_id)
#   end
#   subject { described_class.call(user:) }
#
#   # describe '.call' do
#   #   context 'when user has a lms_id set' do
#   #     let(:lms_id) { "1234" }
#   #
#   #     it 'should return the user' do
#   #       allow(account).to receive(:lms_client).and_return(
#   #         double(
#   #           users: double(show: { 'id' => 'random-id' })
#   #         )
#   #       )
#   #       expect(subject).to eq(user)
#   #     end
#   #   end
#   #
#   #   context 'when user doesnt have a lms_id but is found by email' do
#   #     let(:lms_id) { nil }
#   #     before do
#   #       allow(account).to receive(:lms_client).and_return(
#   #         double(users: double(show: nil ))
#   #       )
#   #       allow(account).to receive(:lms_client).and_return(
#   #         double(users: double(search: [{ 'id' => 'random-id'}]))
#   #       )
#   #     end
#   #     it 'should update the user lms_id' do
#   #       subject
#   #       expect(user.reload.lms_id).to eq('random-id')
#   #     end
#   #     it 'should return the user' do
#   #       expect(subject).to eq(user)
#   #     end
#   #   end
#   #   context 'when user doesnt have a lms_id and is not found by email' do
#   #     let(:lms_id) { nil }
#   #     it 'should update the user lms_id' do
#   #       allow(account).to receive(:lms_client).and_return(double(users: double(show: nil )))
#   #       allow(account).to receive(:lms_client).and_return(double(users: double(search: nil)))
#   #
#   #       expect(subject).to eq(nil)
#   #     end
#   #   end
#   # end
# end
