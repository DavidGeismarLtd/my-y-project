module Stripe
  # retrieving or creating stripe customers whichever mode TEST or live
  # might update the customer with the billing details
  class FindOrCreateCustomerService < ApplicationService
    include StripeSupport
    attr_accessor(
      :billable,
      :account,
      :stripe_mode,
      :billing_detail
    )

    # passing the billing details here means you want to update the stripe customer with the new billing details
    def initialize(billable:, stripe_mode:)
      self.billable = billable
      self.billing_detail = billable.billing_detail
      self.account = billable.account
      self.stripe_mode = stripe_mode
      super()
    end

    def call
      update_billable_with_stripe_customer!
      stripe_customer.id
    end

    protected

    def update_billable_with_stripe_customer!
      billable.update!(
        "stripe_#{stripe_mode}_customer_id": stripe_customer.id
      )
    end

    def stripe_customer
      @stripe_customer ||= find_or_create_stripe_customer
    end

    def find_or_create_stripe_customer
      if billable.send("stripe_#{stripe_mode}_customer_id").present?
        if billing_detail.present?
          update_stripe_customer_with_billing_details
        else
          retrieve_stripe_customer
        end
      else
        create_stripe_customer
      end
    end

    def update_stripe_customer_with_billing_details
      Stripe::Customer.update(
        billable.send("stripe_#{stripe_mode}_customer_id"),
        stripe_customer_params,
        stripe_headers(account:, requested_mode: stripe_mode)
      )
    end

    def create_stripe_customer
      Stripe::Customer.create(
        stripe_customer_params,
        stripe_headers(account:, requested_mode: stripe_mode)
      )
    end

    def retrieve_stripe_customer
      puts '-----------------------retrieve_stripe_customer-----------------------'
      puts "-----------------------stripe_#{stripe_mode}_customer_id-----------------------"
      puts billable.send("stripe_#{stripe_mode}_customer_id")
      puts "-----------------------stripe_#{stripe_mode}_customer_id-----------------------"
      puts '-----------------------stripe_headers(account:, requested_mode: stripe_mode)-----------------------'
      puts stripe_headers(account:, requested_mode: stripe_mode)
      puts '-----------------------stripe_headers(account:, requested_mode: stripe_mode)-----------------------'
      Stripe::Customer.retrieve(
        billable.send("stripe_#{stripe_mode}_customer_id"),
        stripe_headers(account:, requested_mode: stripe_mode)
      )
    end

    def stripe_customer_params
      stripe_params = base_stripe_customer_params
      stripe_params.merge!(custom_fields_customer_params) if billing_detail.billable_kind_company?
      stripe_params
    end

    def base_stripe_customer_params
      {
        email: billable_email,
        name: customer_name,
        preferred_locales: [account.default_language_code],
        phone: billable_phone,
        address: {
          line1: billing_detail&.line_1,
          line2: billing_detail&.line_2,
          city: billing_detail&.city,
          postal_code: billing_detail&.postal_code,
          country: billing_detail&.country
        }
      }
    end

    # company details as custom fields

    def custom_fields_customer_params
      {
        invoice_settings: {
          custom_fields: [
            {
              name: 'Contact full name',
              value: billing_detail.contact_full_name
            }
            # {
            #   name: 'Company Number',
            #   value: billing_detail.company_number || ' '
            # },
            # {
            #   name: 'Tax Number',
            #   value: billing_detail.tax_number
            # }
          ]
        }
      }
    end

    def billable_phone
      if billing_detail.billable_kind_company?
        billing_detail.contact_phone
      else
        billing_detail.phone
      end
    end

    def billable_email
      if billing_detail.billable_kind_company?
        billing_detail.contact_email
      else
        billing_detail.email
      end
    end

    def customer_name
      if billing_detail.billable_kind_company?
        billing_detail.company_name
      else
        "#{billing_detail.first_name} #{billing_detail.last_name}"
      end
    end
  end
end
