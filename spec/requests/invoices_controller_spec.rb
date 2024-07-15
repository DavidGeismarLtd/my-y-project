require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'Invoices', type: :request do
  include_context 'requests_context'

  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, account:) }
  let(:billable) { organization }
  let!(:billing_detail) { create(:billing_detail, billable: organization) }
  let(:invoice) { create(:invoice, user:, account:, billable:) }
  let!(:product) { create(:product, account:) }

  let(:valid_invoice_params) do
    {
      to_full_name: 'John Doe',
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
      ],
      billing_detail_attributes: {
        id: billing_detail.id,
        billable_kind: billing_detail.billable_kind,
        billable_type: billing_detail.billable_type,
        city: billing_detail.city,
        company_name: billing_detail.company_name,
        company_number: billing_detail.company_number,
        contact_email: billing_detail.contact_email,
        contact_first_name: billing_detail.contact_first_name,
        contact_last_name: billing_detail.contact_last_name,
        contact_phone: billing_detail.contact_phone,
        country: billing_detail.country,
        email: billing_detail.email,
        first_name: billing_detail.first_name,
        invoice_prefix: billing_detail.invoice_prefix,
        last_name: billing_detail.last_name,
        line_1: billing_detail.line_1,
        line_2: billing_detail.line_2,
        name: billing_detail.name,
        phone: billing_detail.phone,
        postal_code: billing_detail.postal_code,
        send_invoice_after_checkout: billing_detail.send_invoice_after_checkout,
        tax_number: billing_detail.tax_number
      }
    }
  end

  let(:invalid_invoice_params) do
    {
      invoice_items_attributes: [
        { product_id: product.id, quantity: 2 }
      ]
    }
  end

  before do
    sign_in user
    allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
    allow_any_instance_of(ApplicationController).to receive(:current_billable).and_return(billable)
  end

  describe 'GET /new' do
    it 'renders the new invoice form' do
      get new_invoice_path
      expect(response).to render_template(:new)
    end
  end

  describe 'POST /create' do
    context 'with valid parameters' do
      it 'creates a new invoice' do
        expect do
          post invoices_path, params: { invoice: valid_invoice_params }
        end.to change(Invoice, :count).by(1)

        expect(response).to redirect_to(invoice_path(Invoice.last))
        expect(flash[:success]).to eq(I18n.t('flash.invoices.create.success'))
      end

      it 'copies billing details to the invoice' do
        post invoices_path, params: { invoice: valid_invoice_params }
        invoice = Invoice.last
        expect(invoice.to_city).to eq(billing_detail.city)
        expect(invoice.to_company_name).to eq(billing_detail.company_name)
        expect(invoice.to_contact_email).to eq(billing_detail.contact_email)
        expect(invoice.to_contact_first_name).to eq(billing_detail.contact_first_name)
        expect(invoice.to_contact_last_name).to eq(billing_detail.contact_last_name)
        expect(invoice.to_contact_phone).to eq(billing_detail.contact_phone)
        expect(invoice.to_country).to eq(billing_detail.country)
        expect(invoice.to_email).to eq(billing_detail.email)
        expect(invoice.to_first_name).to eq(billing_detail.first_name)
        expect(invoice.to_last_name).to eq(billing_detail.last_name)
        expect(invoice.to_line_1).to eq(billing_detail.line_1)
        expect(invoice.to_line_2).to eq(billing_detail.line_2)
        expect(invoice.to_phone).to eq(billing_detail.phone)
        expect(invoice.to_postal_code).to eq(billing_detail.postal_code)
        expect(invoice.to_tax_number).to eq(billing_detail.tax_number)
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new invoice' do
        expect do
          post invoices_path, params: { invoice: invalid_invoice_params }
        end.not_to change(Invoice, :count)

        expect(response).to render_template(:new)
        expect(flash[:error]).to be_present
      end
    end
  end

  describe 'GET /show' do
    context 'when account has yunoo as invoicing service' do
      before do
        allow(account).to receive(:invoicing_service_stripe?).and_return(false)
      end

      it 'renders the show template' do
        get invoice_path(invoice)
        expect(response).to render_template(:show)
        expect(assigns(:invoice)).to eq(invoice)
      end
    end
  end
end
