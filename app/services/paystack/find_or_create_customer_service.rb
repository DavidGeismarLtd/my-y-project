module Paystack
  # retrieving or creating paystack customers whichever mode TEST or live
  # might update the customer with the billing details
  class FindOrCreateCustomerService < ApplicationService
    attr_accessor(
      :billable,
      :account,
      :paystack_mode,
      :billing_detail
    )

    # passing the billing details here means you want to update the paystack customer with the new billing details
    def initialize(billable:, paystack_mode:)
      self.billable = billable
      self.billing_detail = billable.billing_detail
      self.account = billable.account
      self.paystack_mode = paystack_mode
      super()
    end

    def call
      update_billable_with_paystack_customer!
      paystack_customer.id
    end

    protected

    def update_billable_with_paystack_customer!
      billable.update!(
        "paystack_#{paystack_mode}_customer_id": paystack_customer.id
      )
    end

    def paystack_customer
      @paystack_customer ||= find_or_create_paystack_customer
    end

    def find_or_create_paystack_customer
      if billable.send("paystack_#{paystack_mode}_customer_id").present?
        if billing_detail.present?
          update_paystack_customer_with_billing_details
        else
          retrieve_paystack_customer
        end
      else
        create_paystack_customer
      end
    end

    def update_paystack_customer_with_billing_details
      paystack_client.update_customer(
        billable.send("paystack_#{paystack_mode}_customer_id"),
        paystack_customer_params
      )
    end

    def create_paystack_customer
      paystack_client.create_customer(paystack_customer_params)
    end

    def retrieve_paystack_customer
      puts '-----------------------retrieve_paystack_customer-----------------------'
      puts "-----------------------paystack_#{paystack_mode}_customer_id-----------------------"
      puts billable.send("paystack_#{paystack_mode}_customer_id")
      puts "-----------------------paystack_#{paystack_mode}_customer_id-----------------------"
      paystack_client.retrieve_customer(billable.send("paystack_#{paystack_mode}_customer_id"))
    end

    # https://paystack.com/docs/api/customer/#create
    def paystack_customer_params
      {
        email: billing_detail&.billable_email,
        first_name:,
        last_name:,
        phone: billing_detail&.billable_phone,
        metadata: {
          company_name: billing_detail&.company_name,
          tax_number: billing_detail&.tax_number,
          company_number: billing_detail&.company_number,
          preferred_locales: [account.default_language_code],
          address: {
            line1: billing_detail&.line_1,
            line2: billing_detail&.line_2,
            city: billing_detail&.city,
            postal_code: billing_detail&.postal_code,
            country: billing_detail&.country
          }
        }
      }
    end

    def first_name
      if billing_detail&.first_name.present?
        billing_detail&.first_name
      else
        billing_detail&.contact_first_name
      end
    end

    def last_name
      if billing_detail&.last_name.present?
        billing_detail&.last_name
      else
        billing_detail&.contact_last_name
      end
    end

    def paystack_client
      @paystack_client ||= ::Paystack::ClientService.call(account, paystack_mode)
    end
  end
end
