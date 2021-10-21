class InvoiceCreationService
  attr_reader :checkout_session, :shop, :stripe_connected_account_id, :user

  def initialize(checkout_session, shop, user, stripe_connected_account_id, payment_transaction)
    @checkout_session = checkout_session
    @user = user
    @account = user.account
    @shop = shop
    @stripe_connected_account_id = stripe_connected_account_id
    @payment_transaction = payment_transaction
    @stripe_customer = Stripe::Customer.retrieve(
      checkout_session.customer,
      stripe_connected_account_header
    )
  end

  def perform
    create_invoice
    create_invoice_items
    OrderFulfillmentMailer.with(customer_email: @user.email).confirm
  end

  private

  def create_invoice
    # for address get_stripe customer
    @invoice = @user.invoices.build(
      account_id: @account.id,
      payment_transaction_id: @payment_transaction.id,
      from_company_name: @account.billing_detail.company_name,
      from_line_1: @account.billing_detail.line_1_address,
      from_line_2: @account.billing_detail.line_2_address,
      from_city: @account.billing_detail.city,
      from_postal_code: @account.billing_detail.postal_code,
      from_country: @account.billing_detail.country,
      from_email: @account.billing_detail.email,
      # invoice_number:
      to_email: @stripe_customer.email,
      to_full_name: @stripe_customer.name,
      to_city: @stripe_customer.address.city,
      to_country: @stripe_customer.address.country,
      to_line_1: @stripe_customer.address.line1,
      to_line_2: @stripe_customer.address.line2,
      to_postal_code: @stripe_customer.address.postal_code,
      tax_number: @checkout_session.customer_details.tax_ids&.first&.value,
      amount_subtotal_cents: @checkout_session.amount_subtotal,
      amount_total_cents: @checkout_session.amount_total,
      amount_tax_cents: @checkout_session.total_details.amount_tax,
      currency: @checkout_session.currency
    )
    @invoice.save!
  end

  def checkout_line_items
    Stripe::Checkout::Session.list_line_items(
      checkout_session.id,
      {},
      stripe_connected_account_header
    )
  end

  def stripe_connected_account_header
    { stripe_account: stripe_connected_account_id }
  end

  def invoice_item_params(invoice_item, applicable_tax_rate = nil)
    return invoice_item unless applicable_tax_rate.present?

    invoice_item.merge!(tax_rates: [applicable_tax_rate.id])
  end

  def create_invoice_items
    checkout_line_items.each do |line_item|
      create_invoice_item(line_item)
    end
  end

  def create_invoice_item(line_item)
    @invoice.invoice_items.create!(
      amount_subtotal: line_item.amount_subtotal,
      description: line_item.description,
      currency: line_item.currency,
      quantity: line_item.quantity
    )
  end

  def applicable_tax_rate_ids
    # check if no tax_rate it returns an []
    tax_rates = Stripe::TaxRate.list(
      { active: true },
      { stripe_account: stripe_connected_account_id }
    )['data']
    tax_rates.map do |tax_rate|
      tax_rate.id if tax_rate['country'] == @stripe_customer.address.country
    end.compact
  end
end
