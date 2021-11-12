require 'rails_helper'

RSpec.describe InvoiceCreationService do
  describe '.perform' do
    let(:account) do
      create(
        :account
      )
    end

    let(:global_config){
      create(:global_config)
    }

    let(:billing_detail){
      create(:billing_detail)
    }

    let(:checkout_session){

    }

    let(:user) {
      create(:user)
    }

    let(:stripe_connected_account_id){
      'random_stripe_connected_account_id'
    }

    let(:payment_transaction_id){
      'random_payment_transaction_id'
    }

    let(:shop) do
      create(
        :shop,
        account: account,
      )
    end

    subject do
      InvoiceCreationService.new(
        checkout_session,
        shop_id,
        user_id,
        stripe_connected_account_id,
        payment_transaction_id
      )
    end
    context 'client is a company' do
      # invoice should have company data such as tax_number
    end
    context 'client is not a company' do
    end
    it 'create a new invoice with correct data' do
      subject.perform
      invoice = Invoice.last
      expect(invoice.account).to eq(account)
      expect(invoice.number).to eq('ECO-23')
      expect(invoice.payment_transaction).to eq(payment_transaction)
      expect(invoice.from_company_name).to eq('MON ENTREPRISE')
      expect(invoice.from_line_1).to eq('10 rue du bac')
      expect(invoice.from_line_2).to eq('rue du bac')
      expect(invoice.from_city).to eq('Paris')
      expect(invoice.from_postal_code).to eq('75100')
      expect(invoice.from_country).to eq('FRANCE')
      expect(invoice.from_email).to eq('monentreprise@gmail.com')
      expect(invoice.from_tax_number).to eq('123456789')
      expect(invoice.to_email).to eq('client@gmail.com')
      expect(invoice.to_full_name).to eq('Jean Client')
      expect(invoice.to_city).to eq('Londres')
      expect(invoice.to_country).to eq('UK')
      expect(invoice.to_line_1).to eq('73 Brunswick House')
      expect(invoice.to_line_2).to eq('Parrs way')
      expect(invoice.to_postal_code).to eq('W69LH')
      expect(invoice.to_tax_number).to eq('7689')
      expect(invoice.amount_subtotal_cents).to eq('1000')
      expect(invoice.amount_total_cents).to eq('1500')
      expect(invoice.amount_tax_cents).to eq('500')
      expect(invoice.currency).to eq('EUR')
    end

    it 'updates billing details current_increment' do
      subject.perform
      expect(billing_detail.current_increment).to_eq(1)
    end

    it 'creates correct invoice items' do
      subject.perform
      invoice = Invoice.last
      expect(invoice.invoice_items.first.to_json).to eq({}.to_json)
      expect(invoice.invoice_items.last.to_json).to eq({}.to_json)
    end

    it 'calls the PdfCreationService' do
      # check that pdfCreationService is called
    end

    it 'calls the OrderFulfillmentMailer' do
      # check that OrderFulfillmentMailer is called
    end
  end
end
