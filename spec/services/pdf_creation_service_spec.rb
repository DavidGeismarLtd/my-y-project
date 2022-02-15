require 'rails_helper'

RSpec.describe PdfCreationService do
  describe '.perform' do
    let(:account) { create(:account, :with_global_config) }
    let(:shop) { create(:shop, account: account) }
    let(:user) { create(:user, account: account) }
    let(:payment_transaction) { create(:payment_transaction, account: account, user: user, shop: shop) }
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
