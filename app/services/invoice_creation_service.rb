class InvoiceCreationService
  attr_reader :checkout_session, :shop, :stripe_connected_account_id, :user

  def initialize(checkout_session, shop_id, user_id, stripe_connected_account_id, payment_transaction_id)
    @checkout_session = JSON.parse(checkout_session)
    @user = User.find(user_id)
    @account = @user.account
    @shop = Shop.find(shop_id)
    @stripe_connected_account_id = stripe_connected_account_id
    @payment_transaction = PaymentTransaction.find(payment_transaction_id)
    Stripe.api_key = stripe_platform_secret_key(@account)
    @stripe_customer = Stripe::Customer.retrieve(
      @checkout_session['customer'],
      stripe_connected_account_header
    )
  end

  def perform
    create_invoice
    create_invoice_items
    PdfCreationService.new(@invoice).perform
    OrderFulfillmentMailer.with(invoice: @invoice).confirm.deliver
  end

  private

  def create_invoice
    # for address get_stripe customer
    @invoice = @user.invoices.build(
      account_id: @account.id,
      number: @account.billing_detail.next_invoice_number,
      payment_transaction_id: @payment_transaction.id,
      from_company_name: @account.billing_detail.company_name,
      from_company_number: @account.billing_detail.company_number,
      from_line_1: @account.billing_detail.line_1_address,
      from_line_2: @account.billing_detail.line_2_address,
      from_city: @account.billing_detail.city,
      from_postal_code: @account.billing_detail.postal_code,
      from_country: @account.billing_detail.country,
      from_email: @account.billing_detail.email,
      from_tax_number: @account.billing_detail.tax_number,
      to_email: @stripe_customer.email,
      to_full_name: @stripe_customer.name,
      to_city: @stripe_customer.address.city,
      to_country: @stripe_customer.address.country,
      to_line_1: @stripe_customer.address.line1,
      to_line_2: @stripe_customer.address.line2,
      to_postal_code: @stripe_customer.address.postal_code,
      to_tax_number: @checkout_session['customer_details']['tax_ids']&.first.try(:[], 'value'),
      amount_subtotal_cents: @checkout_session['amount_subtotal'],
      amount_total_cents: @checkout_session['amount_total'],
      amount_tax_cents: @checkout_session['total_details']['amount_tax'],
      currency: @checkout_session['currency']
    )
    @invoice.save!
    @account.billing_detail.update(
      current_increment: @account.billing_detail.current_increment + 1
    )
  end

  def checkout_line_items
    Stripe::Checkout::Session.list_line_items(
      @checkout_session['id'],
      {},
      stripe_connected_account_header
    )
  end

  def stripe_connected_account_header
    { stripe_account: stripe_connected_account_id }
  end

  def create_invoice_items
    checkout_line_items.each do |line_item|
      create_invoice_item(line_item)
    end
  end

  def create_invoice_item(line_item)
    @invoice.invoice_items.create!(
      amount_subtotal_cents: line_item.amount_subtotal,
      description: line_item.description,
      currency: line_item.currency,
      quantity: line_item.quantity
    )
  end

  def stripe_platform_secret_key(account)
    env_var = account.stripe_account_mode_test? ? 'STRIPE_PLATFORM_TEST_SECRET_KEY' : 'STRIPE_PLATFORM_SECRET_KEY'
    ENV.fetch(env_var)
  end
end
