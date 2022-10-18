class InvoiceCreationService < ApplicationService
  include StripeSupport
  attr_accessor(
    :checkout_session,
    :shop,
    :stripe_connected_account_id,
    :user,
    :account,
    :payment_transaction
  )

  def initialize(stripe_connected_account_id, payment_transaction_id)
    self.payment_transaction = PaymentTransaction.find(payment_transaction_id)
    self.checkout_session = payment_transaction.stripe_checkout_session
    self.user = payment_transaction.user
    self.account = payment_transaction.account
    self.shop = payment_transaction.shop
    self.stripe_connected_account_id = stripe_connected_account_id
    super()
  end

  def call
    Mobility.with_locale transaction_locale do
      payment_transaction.invoice&.destroy!
      create_invoice
      create_invoice_items
      MoneyRails.default_currency = shop&.currency || 'EUR'
      PdfCreationService.call(invoice, 'invoices/show.html.erb')
      OrderFulfillmentMailer.with(invoice: invoice).confirm.deliver
    end
  end

  private

  def transaction_locale
    payment_transaction.stripe_checkout_session['metadata'].try(:[], 'user_locale') || account.default_locale
  end

  def create_invoice
    # for address get_stripe customer
    invoice.save!
    account.billing_detail.update(
      current_increment: account.billing_detail.current_increment + 1
    )
  end

  def invoice
    @invoice ||= user.invoices.build(invoice_params)
  end

  def invoice_params
    {
      account_id: account.id,
      number: account.billing_detail.next_invoice_number,
      payment_transaction_id: payment_transaction.id,
      from_company_name: account.billing_detail.company_name,
      from_company_number: account.billing_detail.company_number,
      from_line_1: account.billing_detail.line_1_address,
      from_line_2: account.billing_detail.line_2_address,
      from_city: account.billing_detail.city,
      from_postal_code: account.billing_detail.postal_code,
      from_country: account.billing_detail.country,
      from_email: account.billing_detail.email,
      from_tax_number: account.billing_detail.tax_number,
      to_email: stripe_customer['email'],
      to_full_name: stripe_customer['name'],
      to_city: stripe_customer['address']['city'],
      to_country: stripe_customer['address']['country'],
      to_line_1: stripe_customer['address']['line1'],
      to_line_2: stripe_customer['address']['line2'],
      to_postal_code: stripe_customer['address']['postal_code'],
      to_tax_number: to_tax_number,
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

  def stripe_line_items
    @stripe_line_items ||= stripe_checkout_session['line_items']['data']
  end

  def stripe_checkout_session
    @stripe_checkout_session ||= @payment_transaction.stripe_checkout_session
  end

  def stripe_connected_account_header
    {
      stripe_account: stripe_connected_account_id,
      api_key: stripe_platform_secret_key(account, payment_mode)
    }
  end

  def create_invoice_items
    stripe_line_items.each do |line_item|
      create_invoice_item(line_item)
    end
  end

  def create_invoice_item(line_item)
    invoice.invoice_items.create!(
      product: product_for_line_item(line_item),
      total_without_tax_cents: line_item['amount_subtotal'],
      description: line_item['description'],
      currency: line_item['currency'],
      quantity: line_item['quantity']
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
