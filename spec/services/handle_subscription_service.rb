require 'rails_helper'

RSpec.describe HandleSubscriptionService do
  xdescribe '.perform' do
    let(:checkout_session) { create(:checkout_session) }
    let(:stripe_event) { create(:stripe_event) }
    let(:payment_transaction) { create(:payment_transaction) }

    context 'payment was ok' do
      it 'should renew the subscription for another period (updates the deactivation date on 360Learning)' do
        # let(:billing_detail) deactivate automatic sending
        OrderFulfillment.perform(checkout_session, stripe_event, payment_transaction)
        # expect(invoice.pdf_record.attached?).to eq(true)
      end
    end

    context 'payment fails' do
      it 'should cancel the subscription update the deactivation date on 360Learning' do
        # let(:billing_detail) activate automatic sending
        OrderFulfillment.perform(checkout_session, stripe_event, payment_transaction)
        # expect(invoice.pdf_record.attached?).to eq(true)
      end
    end
  end
end
