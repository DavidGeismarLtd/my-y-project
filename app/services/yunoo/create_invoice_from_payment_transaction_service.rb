module Yunoo
  class CreateInvoiceFromPaymentTransactionService < ApplicationService
    attr_accessor(
      :checkout_session,
      :shop,
      :user,
      :account,
      :payment_transaction
    )

    def initialize(payment_transaction_id)
      self.payment_transaction = PaymentTransaction.find(payment_transaction_id)
      self.checkout_session = payment_transaction.stripe_checkout_session
      self.user = payment_transaction.user
      self.account = payment_transaction.account
      self.shop = payment_transaction.shop
      super()
    end

    def call
      I18n.locale = transaction_locale
      payment_transaction.invoice&.destroy!
      create_invoice
      create_invoice_items
      MoneyRails.default_currency = account.default_currency_code
      Yunoo::CreateInvoiceService.call(invoice)
      OrderFulfillmentMailer.with(invoice:).confirm.deliver_later
    end

    private

    def transaction_locale
      payment_transaction.stripe_checkout_session['metadata'].try(:[], 'user_locale') || account.default_locale
    end

    def create_invoice
      # for address get_stripe customer
      invoice.save!
      global_config.update(
        billing_details_current_increment: global_config.billing_details_current_increment + 1
      )
    end

    def invoice
      @invoice ||= user.invoices.build(invoice_params)
    end

    def global_config
      @global_config ||= account.global_config
    end

    def invoice_params
      {
        account_id: account.id,
        number: global_config.next_invoice_number,
        originator: payment_transaction,
        from_company_name: global_config.billing_details_company_name,
        from_company_number: global_config.billing_details_company_number,
        from_line_1: global_config.billing_details_line_1,
        from_line_2: global_config.billing_details_line_2,
        from_city: global_config.billing_details_city,
        from_postal_code: global_config.billing_details_zip_code,
        from_country: global_config.billing_details_country,
        from_email: global_config.billing_details_email,
        from_tax_number: global_config.billing_details_tax_number,
        to_email:,
        to_full_name:,
        to_city:,
        to_country:,
        to_line_1:,
        to_line_2:,
        to_postal_code:,
        to_tax_number:,
        total_without_tax_cents: payment_transaction.total_without_tax_cents,
        total_with_tax_cents: payment_transaction.total_with_tax_cents,
        total_tax_cents: payment_transaction.total_tax_cents,
        total_discount_cents: payment_transaction.total_discount_cents,
        currency:,
        billable: user,
        status: 'paid'
      }
    end

    def currency
      if account.payment_processor_stripe?
        stripe_checkout_session['currency']
      elsif account.payment_processor_paystack?
        payment_transaction.paystack_data['currency']
      end
    end

    def to_email
      if account.payment_processor_stripe?
        stripe_customer['email']
      elsif account.payment_processor_paystack?
        paystack_customer['email']
      end
    end

    def to_tax_number
      @to_tax_number ||= if user.organization_owner?
                           user.organization.tax_number
                         else
                           user.tax_number
                         end
    end

    def to_full_name
      if account.payment_processor_stripe?
        stripe_customer['name']
      elsif account.payment_processor_paystack?
        "#{paystack_customer['first_name']} #{paystack_customer['last_name']}"
      end
    end

    def to_city
      if account.payment_processor_stripe?
        stripe_customer['address']['city']
      elsif account.payment_processor_paystack?
        ''
      end
    end

    def to_country
      if account.payment_processor_stripe?
        stripe_customer['address']['country']
      elsif account.payment_processor_paystack?
        ''
      end
    end

    def to_line_1
      if account.payment_processor_stripe?
        stripe_customer['address']['line1']
      elsif account.payment_processor_paystack?
        ''
      end
    end

    def to_line_2
      if account.payment_processor_stripe?
        stripe_customer['address']['line2']
      elsif account.payment_processor_paystack?
        ''
      end
    end

    def to_postal_code
      if account.payment_processor_stripe?
        stripe_customer['address']['postal_code']
      elsif account.payment_processor_paystack?
        ''
      end
    end

    def paystack_customer
      @paystack_customer ||= payment_transaction.paystack_data['customer']
    end

    def stripe_customer
      @stripe_customer ||= stripe_checkout_session['customer']
    end

    def stripe_line_items
      @stripe_line_items ||= stripe_checkout_session['line_items']['data']
    end

    def stripe_checkout_session
      @stripe_checkout_session ||= @payment_transaction.stripe_checkout_session
    end

    def create_invoice_items
      stripe_line_items.each do |line_item|
        create_invoice_item(line_item)
      end
    end

    def create_invoice_item(line_item)
      invoice.line_items.create!(
        product: product_for_line_item(line_item),
        total_without_tax_cents: line_item['amount_subtotal'],
        description: line_item['description'],
        currency: line_item['currency'],
        quantity: line_item['quantity'],
        account_id: global_config.account_id
      )
    end

    def product_for_line_item(line_item)
      Product.find_by(
        "stripe_#{payment_mode}_product_id": line_item['price']['product']['id']
      )
    end

    def payment_mode
      @payment_mode ||= payment_transaction.stripe_checkout_session['id'].starts_with?('cs_test') ? 'test' : 'live'
    end
  end
end
