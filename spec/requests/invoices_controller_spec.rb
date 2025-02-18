# spec/requests/invoices_spec.rb

require 'rails_helper'
require_relative 'shared_context'

RSpec.describe 'Invoices', type: :request do
  include_context 'requests_context'

  let(:user) { create(:user, :customer, account:) }
  let(:product) { create(:product, account:) }
  let(:invoice_params) do
    {
      billable_kind: 'individual',
      to_country: 'US',
      to_first_name: 'John',
      to_last_name: 'Doe',
      to_email: 'john.doe@example.com',
      to_phone: '123-456-7890',
      to_line_1: '123 Main St',
      to_line_2: 'Apt 4',
      to_city: 'Anytown',
      to_postal_code: '12345',
      to_company_name: 'Company Inc.',
      to_tax_number: 'TAX123',
      to_contact_first_name: 'John',
      to_contact_last_name: 'Doe',
      to_contact_email: 'john.doe@example.com',
      to_contact_phone: '123-456-7890',
      line_items_attributes: [
        { product_id: product.id, quantity: 2 }
      ]
    }
  end

  before do
    sign_in user
  end

  describe 'GET /new' do
    it 'renders the new template with a new invoice and billing detail' do
      get new_invoice_path(locale: :fr, product_id: product.id)
      expect(response).to have_http_status(:ok)
    end

    it 'authorizes the invoice' do
      expect_any_instance_of(InvoicesController).to receive(:authorize).with(instance_of(Invoice))
      get new_invoice_path(locale: :fr, product_id: product.id)
    end
  end

  describe 'POST /create' do
    context 'with valid params' do
      it 'creates a new Invoice' do
        expect do
          post invoices_path, params: { invoice: invoice_params, locale: :fr }
        end.to change(Invoice, :count).by(1)
      end

      it 'redirects to the created invoice' do
        post invoices_path, params: { invoice: invoice_params, locale: :fr }
        expect(response).to redirect_to(invoice_path(Invoice.last))
      end

      it 'enqueues the CreateInvoiceJob' do
        expect("#{account.invoicing_service.classify}::CreateInvoiceJob".constantize).to receive(:perform_later).with(instance_of(Integer))
        post invoices_path, params: { invoice: invoice_params, locale: :fr }
      end
    end

    context 'with invalid params' do
      before do
        allow_any_instance_of(Invoice).to receive(:save).and_return(false)
      end

      it 'does not create a new Invoice' do
        expect do
          post invoices_path, params: { invoice: invoice_params, locale: :fr, product_id: product.id }
        end.not_to change(Invoice, :count)
      end

      it 're-renders the new template with billing detail' do
        post invoices_path, params: { invoice: invoice_params, locale: :fr, product_id: product.id }
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'GET /show' do
    let(:invoice) { create(:invoice, account:, billable: user, user:) }

    it 'renders the show template with the requested invoice' do
      get invoice_path(invoice, locale: :fr)
      expect(response).to have_http_status(:ok)
    end
  end
end
