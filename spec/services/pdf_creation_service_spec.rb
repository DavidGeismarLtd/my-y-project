require 'rails_helper'

RSpec.describe PdfCreationService do
  describe '.perform' do
    let(:account) { create(:account) }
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
    subject do
      PdfCreationService.new(invoice)
    end

    it 'creates a pdf and attaches it to the invoice' do
      subject.perform
      expect(invoice.pdf_record.attached?).to eq(true)
    end
  end
end
