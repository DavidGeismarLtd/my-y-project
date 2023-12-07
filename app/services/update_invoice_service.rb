class UpdateInvoiceService < ApplicationService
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
    MoneyRails.default_currency = account.default_currency_code
    invoice.update(invoice_params)
    PdfCreationService.call(invoice, 'invoices/show.html.erb')
    OrderFulfillmentMailer.with(invoice:).confirm.deliver
  end

  private

  def invoice
    @invoice ||= payment_transaction.invoice
  end

  def global_config
    @global_config ||= account.global_config
  end

  def transaction_locale
    payment_transaction.stripe_checkout_session['metadata'].try(:[], 'user_locale') || account.default_locale
  end

  def invoice_params
    {
      account_id: account.id,
      number: invoice.number,
      payment_transaction_id: payment_transaction.id,
      from_company_name: global_config.billing_details_company_name,
      from_company_number: global_config.billing_details_company_number,
      from_line_1: global_config.billing_details_line_1,
      from_line_2: global_config.billing_details_line_2,
      from_city: global_config.billing_details_city,
      from_postal_code: global_config.billing_details_postal_code,
      from_country: global_config.billing_details_country,
      from_email: global_config.billing_details_email,
      from_tax_number: global_config.billing_details_tax_number,
      to_email: stripe_customer['email'],
      to_full_name: stripe_customer['name'],
      to_city: stripe_customer['address']['city'],
      to_country: stripe_customer['address']['country'],
      to_line_1: stripe_customer['address']['line1'],
      to_line_2: stripe_customer['address']['line2'],
      to_postal_code: stripe_customer['address']['postal_code'],
      to_tax_number:,
      total_without_tax_cents: payment_transaction.total_without_tax_cents,
      total_with_tax_cents: payment_transaction.total_with_tax_cents,
      total_tax_cents: payment_transaction.total_tax_cents,
      total_discount_cents: payment_transaction.total_discount_cents,
      currency: stripe_checkout_session['currency']
    }
  end

  def to_tax_number
    @to_tax_number ||= if user.organization_owner?
                         user.organization.tax_number
                       else
                         user.tax_number
                       end
  end

  def stripe_customer
    @stripe_customer ||= stripe_checkout_session['customer']
  end

  def stripe_checkout_session
    @stripe_checkout_session ||= payment_transaction.stripe_checkout_session
  end
end
