# spec/requests/invoices_spec.rb

require 'rails_helper'
require_relative 'shared_context'
RSpec.describe 'Invoices', type: :request do
  include_context 'requests_context'

  let(:user) { create(:user, account:) }
  let(:organization) { create(:organization, account:) } # Assuming the organization belongs to the account
  let(:billable) { organization } # or user, depending on the context
  let(:invoice) { create(:invoice, user:, account:, billable:) }
  let(:invoice_params) do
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
      billable_kind: 'organization',
      is_company: true,
      invoice_items_attributes: [
        { product_id: 1, quantity: 2 }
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
      get new_invoice_path('fr')
      expect(response).to render_template(:new)
    end
  end

  describe 'POST /create' do
    context 'with valid parameters' do
      it 'creates a new invoice' do
        expect do
          post invoices_path('fr'), params: { invoice_billing_detail_form: invoice_params }
        end.to change(Invoice, :count).by(1)

        expect(response).to redirect_to(invoice_path(Invoice.last))
        expect(flash[:success]).to eq(I18n.t('flash.invoices.create.success'))
      end
    end

    context 'with invalid parameters' do
      it 'does not create a new invoice' do
        allow_any_instance_of(InvoiceBillingDetailForm).to receive(:save).and_return(false)

        post invoices_path('fr'), params: { invoice_billing_detail_form: invoice_params }
        expect(response).to redirect_to(new_invoice_path)
        expect(flash[:error]).to be_present
      end
    end
  end

  describe 'GET /show' do
    context 'when account has stripe_invoicing disabled' do
      before do
        allow(account).to receive(:stripe_invoicing).and_return(false)
      end

      it 'renders the show template' do
        get invoice_path('fr', invoice)
        expect(response).to render_template(:show)
        expect(assigns(:invoice)).to eq(invoice)
      end

      it 'renders the PDF' do
        get invoice_path('fr', invoice, format: :pdf)
        expect(response.headers['Content-Type']).to eq 'application/pdf'
      end
    end
  end
end
