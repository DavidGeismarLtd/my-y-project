# spec/services/yunoo/create_invoice_service_spec.rb

require 'rails_helper'

RSpec.describe Yunoo::CreateInvoiceService, type: :service do
  let(:account) { create(:account, :with_global_config) }
  let(:user) { create(:user, account:) }
  let(:invoice) { create(:invoice, account:, user:) }
  let(:local_file) { "/tmp/file-#{invoice.number}.pdf" }

  subject { described_class.new(invoice) }

  before do
    allow(PdfCreationService).to receive(:call).and_return(local_file)
    allow(File).to receive(:open).and_return(StringIO.new('PDF content'))
    allow(invoice.pdf_record).to receive(:attach)
  end

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.invoice).to eq(invoice)
      expect(subject.account).to eq(account)
    end
  end

  describe '#call' do
    it 'creates a PDF file and attaches it to the invoice' do
      expect(PdfCreationService).to receive(:call).with(invoice.number, 'invoices/yunoo_invoice',
                                                        invoice:).and_return(local_file)
      expect(File).to receive(:open).with(local_file)
      expect(invoice.pdf_record).to receive(:attach).with(
        io: kind_of(StringIO),
        filename: "#{invoice.number}.pdf"
      )

      subject.call
    end
  end
end
