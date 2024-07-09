# spec/forms/invoice_billing_detail_form_spec.rb

require 'rails_helper'

RSpec.describe InvoiceBillingDetailForm, type: :model do
  let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, account:) } # Assuming the organization belongs to the account
  let(:billable) { organization } # or user, depending on the context
  let(:global_config) { account.global_config }
  let!(:product) { create(:product, account:) }
  let(:valid_invoice_params) do
    {
      to_full_name: 'John Doe',
      to_first_name: 'John',
      to_last_name: 'Doe',
      to_email: 'john@example.com',
      to_phone: '123456789',
      to_tax_number: '1234567890',
      to_line_1: '123 Main Street',
      to_line_2: 'Apt 4',
      to_city: 'Somewhere',
      to_country: 'USA',
      to_postal_code: '12345',
      to_company_name: 'Acme Corp',
      to_contact_first_name: 'John',
      to_contact_last_name: 'Doe',
      to_contact_email: 'contact@example.com',
      billable_kind: 'company',
      invoice_items_attributes: [
        { product_id: product.id, quantity: 2 }
      ]
    }
  end
  let(:invalid_invoice_params) do
    {
      invoice_items_attributes: [
        { product_id: product.id, quantity: 2 }
      ]
    }
  end

  subject { described_class.new(valid_invoice_params, global_config, user, billable) }

  describe '#initialize' do
    it 'initializes with given parameters' do
      expect(subject.current_user).to eq(user)
      expect(subject.current_billable).to eq(billable)
      expect(subject.invoice_params).to eq(valid_invoice_params)
      expect(subject.invoice).to be_a_new(Invoice)
      expect(subject.global_config).to eq(global_config)
      expect(subject.invoice_items).to eq(valid_invoice_params[:invoice_items_attributes])
    end
  end

  describe '#save' do
    context 'with valid parameters' do
      it 'saves the invoice and billing details' do
        expect { subject.save }.to change { Invoice.count }.by(1)
        expect(subject.errors).to be_empty
      end
    end

    context 'with invalid parameters' do
      subject { described_class.new(invalid_invoice_params, global_config, user, billable) }

      it 'does not save the invoice and adds errors' do
        subject.save
        expect(subject.errors).not_to be_empty
        expect(Invoice.count).to eq(0)
      end
    end
  end

  describe '#save_invoice!' do
    it 'assigns correct attributes to the invoice' do
      subject.save
      invoice = subject.invoice

      expect(invoice.user).to eq(user)
      expect(invoice.billable).to eq(billable)
      expect(invoice.from_company_name).to eq(global_config.billing_details_company_name)
      expect(invoice.from_company_number).to eq(global_config.billing_details_company_number)
      expect(invoice.from_line_1).to eq(global_config.billing_details_line_1)
      expect(invoice.from_line_2).to eq(global_config.billing_details_line_2)
      expect(invoice.from_city).to eq(global_config.billing_details_city)
      expect(invoice.from_postal_code).to eq(global_config.billing_details_zip_code)
      expect(invoice.from_country).to eq(global_config.billing_details_country)
      expect(invoice.from_email).to eq(global_config.billing_details_email)
      expect(invoice.from_tax_number).to eq(global_config.billing_details_tax_number)
    end
  end

  describe '#save_billing_details!' do
    it 'assigns correct attributes to the billing detail' do
      subject.save
      billing_detail = subject.invoice.billable.billing_detail

      expect(billing_detail.company_name).to eq(valid_invoice_params[:to_company_name])
      expect(billing_detail.tax_number).to eq(valid_invoice_params[:to_tax_number])
      expect(billing_detail.email).to eq(valid_invoice_params[:to_email])
      expect(billing_detail.line_1).to eq(valid_invoice_params[:to_line_1])
      expect(billing_detail.line_2).to eq(valid_invoice_params[:to_line_2])
      expect(billing_detail.city).to eq(valid_invoice_params[:to_city])
      expect(billing_detail.postal_code).to eq(valid_invoice_params[:to_postal_code])
      expect(billing_detail.country).to eq(valid_invoice_params[:to_country])
      expect(billing_detail.phone).to eq(valid_invoice_params[:to_phone])
      expect(billing_detail.first_name).to eq(valid_invoice_params[:to_contact_first_name])
      expect(billing_detail.last_name).to eq(valid_invoice_params[:to_contact_last_name])
      expect(billing_detail.contact_first_name).to eq(valid_invoice_params[:to_contact_first_name])
      expect(billing_detail.contact_last_name).to eq(valid_invoice_params[:to_contact_last_name])
      expect(billing_detail.contact_email).to eq(valid_invoice_params[:to_contact_email])
      expect(billing_detail.contact_phone).to eq(valid_invoice_params[:to_contact_phone])
      expect(billing_detail.billable_kind).to eq(valid_invoice_params[:billable_kind])
    end
  end
end
