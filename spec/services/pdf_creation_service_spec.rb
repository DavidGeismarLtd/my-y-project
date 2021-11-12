require 'rails_helper'

RSpec.describe PdfCreationService do
  describe '.perform' do
    let(:invoice) { create(:invoice) }
    subject do
      PdfCreationService.new(invoice)
    end

    it 'creates a pdf and attaches it to the invoice' do
      subject.perform
      expect(invoice.pdf_record.attached?).to eq(true)
    end
  end
end
