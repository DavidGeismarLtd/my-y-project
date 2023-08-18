require 'rails_helper'

RSpec.describe Subscriptions::HandleCancelationService do
  describe '.call' do
    let(:subject) { described_class.call(subscription:, cancelation_event:) }
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:payment_transaction) { create(:payment_transaction, account:) }
    let(:user) { create(:user, account:) }
    let(:subscription) { create(:subscription, :with_registrations, account:, payment_transaction:, user:) }
    let(:cancelation_event) { create(:stripe_event, :subscription_canceled, account:) }
    before do
      allow_any_instance_of(Registration).to receive(:revoke_access!).and_return(true)
    end
    it 'should revoke each registrations' do
      subscription.registrations.each do |registration|
        expect(registration).to receive(:revoke_access!).with(stripe_event: cancelation_event,
                                                              rationale: 'subscription_canceled')
      end
      subject
    end

    context 'with organization credits' do
      let!(:organization_credit_1) { create(:organization_credit, account:, subscription:) }
      let!(:organization_credit_2) { create(:organization_credit, account:, subscription:) }
      it 'should cancel organization credits' do
        subject
        expect(organization_credit_1.reload.status).to eq('canceled')
        expect(organization_credit_2.reload.status).to eq('canceled')
        expect(organization_credit_1.reload.cancelation_event_id).to eq(cancelation_event.id)
        expect(organization_credit_2.reload.cancelation_event_id).to eq(cancelation_event.id)
      end
    end
  end
end
