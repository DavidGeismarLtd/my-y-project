require 'rails_helper'

RSpec.describe PdfCreationService do
  describe '.perform' do
    let(:account) { create(:account, :with_global_config) }
    let(:shop) { create(:shop, account: account) }
    let(:user) { create(:user, account: account) }
    let(:stripe_event) do
      create(
        :stripe_event,
        account: account
      )
    end
    let(:payment_transaction) do
      create(:payment_transaction, stripe_event: stripe_event, account: account, user: user, shop: shop)
    end
    let(:invoice) do
      create(
        :invoice,
        account: account,
        user: user,
        payment_transaction: payment_transaction
      )
    end
    before { PdfCreationService.new(invoice).perform }

    it 'creates a pdf and attaches it to the invoice' do
      expect(invoice.pdf_record).to be_attached
    end
  end
end
