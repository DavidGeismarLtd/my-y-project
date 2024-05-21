require 'rails_helper'

RSpec.describe PdfCreationService do
  describe '.call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    let(:shop) { create(:shop, account:) }
    let(:user) { create(:user, account:) }
    let(:stripe_event) do
      create(
        :stripe_event,
        account:
      )
    end
    let(:payment_transaction) do
      create(:payment_transaction, stripe_event:, account:, user:, shop:)
    end
    let(:invoice) do
      create(
        :invoice,
        account:,
        user:,
        billable: user,
        originator: payment_transaction
      )
    end
    before do
      allow(ActsAsTenant).to receive(:current_tenant).and_return(account)
      PdfCreationService.call(invoice, 'invoices/show')
    end

    it 'creates a pdf and attaches it to the invoice' do
      expect(invoice.pdf_record).to be_attached
    end
  end
end
