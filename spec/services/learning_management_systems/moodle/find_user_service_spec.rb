require 'rails_helper'

RSpec.describe LearningManagementSystems::Moodle::FindUserService do
  let(:account) do
    create(:account, :moodle, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
  end
  let(:user) do
    create(:user, :customer, account:, lms_id:)
  end
  subject { described_class.call(user:) }

  describe '.call' do
    context 'when user has a lms_id set' do
      let(:lms_id) { '1234' }
      before do
        allow_any_instance_of(MoodleRb::Users).to receive(:show).and_return({ 'id' => 'random-id' })
        # allow(account).to receive(:lms_client).and_return(
        #   double(
        #     users: double(show: { 'id' => 'random-id' })
        #   )
        # )
      end

      it 'should return the user' do
        expect(subject).to eq({ 'id' => 'random-id' })
      end
    end

    context 'when user doesnt have a lms_id but is found by email' do
      let(:lms_id) { nil }
      before do
        allow_any_instance_of(MoodleRb::Users).to receive(:show).and_return(nil)
        allow_any_instance_of(MoodleRb::Users).to receive(:search).and_return([{ 'id' => 'random-id' }])

        # allow(account).to receive(:lms_client).and_return(
        #   double(users: double(show: nil))
        # )
        # allow(account).to receive(:lms_client).and_return(
        #   double(users: double(search: [{ 'id' => 'random-id' }]))
        # )
      end
      it 'should update the user lms_id', :clean_db do
        subject
        expect(user.reload.lms_id).to eq('random-id')
      end
      it 'should return the user' do
        expect(subject).to eq({ 'id' => 'random-id' })
      end
    end
    context 'when user doesnt have a lms_id and is not found by email' do
      before do
        allow_any_instance_of(MoodleRb::Users).to receive(:show).and_return(nil)
        allow_any_instance_of(MoodleRb::Users).to receive(:search).and_return([])
      end
      let(:lms_id) { nil }
      it 'should update the user lms_id', :clean_db do
        expect(subject).to eq(nil)
      end
    end
  end
end
