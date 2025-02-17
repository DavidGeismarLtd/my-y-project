require 'rails_helper'

RSpec.describe LearningManagementSystems::RiseUp::UpdateUserSuspendDateService, type: :service do
  let(:account) { instance_double('Account', lms_client:) }
  let(:lms_client) { instance_double('LmsClient') }
  let(:user) do
    instance_double(
      'User',
      account:,
      lms_suspension_date: existing_suspension_date,
      lms_id: '123'
    )
  end

  let(:product_access_period_in_days) { 30 }
  let(:existing_suspension_date) { nil }

  # This represents the new date returned by the LMS after updating.
  # For simplicity, we can mock it as the same as the `new_suspension_date`,
  # or you can use any other value you want to test.
  let(:rise_up_user) { instance_double('RiseUp::User', suspenddate: updated_lms_date) }
  let(:updated_lms_date) { (Time.current + product_access_period_in_days.days).strftime('%Y-%m-%d %H:%M:%S') }

  before do
    allow(lms_client).to receive(:update_user).and_return(rise_up_user)
    # We can stub out #update if using a real ActiveRecord object in your app,
    # but here we just assume it's an instance double with #update method.
    allow(user).to receive(:update)
  end

  subject(:service_call) do
    described_class.call(
      user:,
      product_access_period_in_days:
    )
  end

  describe '#call' do
    context 'when user.lms_suspension_date is nil' do
      let(:existing_suspension_date) { nil }

      it 'calls the LMS client to update the user' do
        service_call
        expect(lms_client).to have_received(:update_user).with(
          "123",
          hash_including(:suspenddate)
        )
      end

      it 'updates the user with the suspend_date returned by the LMS' do
        service_call
        expect(user).to have_received(:update).with(lms_suspension_date: updated_lms_date)
      end
    end

    context 'when user.lms_suspension_date is >= new_suspension_date' do
      let(:existing_suspension_date) { 3.days.from_now } # e.g. 3 days from now
      let(:product_access_period_in_days) { 2 }          # e.g. 2 days from now => new is less than existing

      it 'does not call the LMS client' do
        service_call
        expect(lms_client).not_to have_received(:update_user)
      end

      it 'does not update the user record locally' do
        service_call
        expect(user).not_to have_received(:update)
      end
    end

    context 'when user.lms_suspension_date is < new_suspension_date' do
      let(:existing_suspension_date) { 1.day.from_now }  # e.g. 1 day from now
      let(:product_access_period_in_days) { 5 }          # new date is 5 days from now => bigger than existing

      it 'calls the LMS client to update the user' do
        service_call
        expect(lms_client).to have_received(:update_user).with(
          "123",
          hash_including(:suspenddate)
        )
      end

      it 'updates the user with the suspend_date returned by the LMS' do
        service_call
        expect(user).to have_received(:update).with(lms_suspension_date: updated_lms_date)
      end
    end
  end
end
