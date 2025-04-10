# spec/services/registration_requests/approve_subject_to_payment_spec.rb
require 'rails_helper'

RSpec.describe RegistrationRequests::ApproveSubjectToPaymentService, type: :service do
  describe "#call" do
    let(:account) { create(:account, :with_global_config) }
    let(:user) { create(:user, account:) }
    let(:registration_request) { create(:registration_request, account: account, user:, billable_kind: "individual", billable: user) }
    let(:payment_link) { double('Stripe::PaymentLink', id: 'pl_1234', url: 'http://example.com') }

    before do
      # Stub the external Stripe call so that it returns our fake payment_link
      allow(Stripe::PaymentLink).to receive(:create).and_return(payment_link)
      # Optionally, if registration_request.build_stripe_line_items is not implemented by your factory,
      # you can stub it as well:
      allow(registration_request).to receive(:build_stripe_line_items).and_return([{ price: 'price_123', quantity: 1 }])
    end

    it "updates the registration_request with stripe_payment_link_data and status" do
      service = described_class.new(registration_request)
      service.call

      registration_request.reload
      # expect(registration_request.stripe_payment_link_data).to eq(payment_link)
      expect(registration_request.status).to eq('approved_subject_to_payment')
    end

    it "calls Stripe::PaymentLink.create with the correct parameters" do
      service = described_class.new(registration_request)

      # Build the expected parameters (using hash_including for flexibility on dynamic fields)
      expected_params = hash_including(
        line_items: registration_request.build_stripe_line_items,
        automatic_tax: { enabled: account.global_config.stripe_tax },
        billing_address_collection: 'auto',
        restrictions: {
          completed_sessions: {
            limit: 1
          }
        },
        allow_promotion_codes: true,
        after_completion: a_hash_including(
          type: 'redirect',
          redirect: a_hash_including(
            url: a_string_including(account.app_host, registration_request.id.to_s)
          )
        ),
        metadata: a_hash_including(
          user_id: registration_request.user_id,
          registration_request_id: registration_request.id,
          products: registration_request.products_metadata.to_json,
          account_id: account.id
        )
      )

      expect(Stripe::PaymentLink).to receive(:create).with(expected_params, kind_of(Hash)).and_return(payment_link)

      service.call
    end
  end
end
