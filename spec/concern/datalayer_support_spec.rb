require 'rails_helper'

RSpec.describe DatalayerSupportdo
  describe '.datalayer_payload' do
    let(:checkout_session) { create(:checkout_session) }
    let(:stripe_event) { create(:stripe_event) }
    let(:payment_transaction) { create(:payment_transaction) }

    context 'Automatic invoicing is not activated' do
      it 'should not call InvoiceCreationJob' do
        # let(:billing_detail) deactivate automatic sending
        OrderFulfillment.perform(checkout_session, stripe_event, payment_transaction)
        # expect(invoice.pdf_record.attached?).to eq(true)
      end
    end

    context 'Automatic invoicing is activated' do
      it 'should call InvoiceCreationJob' do
        # let(:billing_detail) activate automatic sending
        OrderFulfillment.perform(checkout_session, stripe_event, payment_transaction)
        # expect(invoice.pdf_record.attached?).to eq(true)
      end
    end
  end
end
