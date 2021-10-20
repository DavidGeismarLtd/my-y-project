class InvoiceCreationService
  attr_reader :checkout_session, :shop, :stripe_connected_account_id, :user

  def initialize(checkout_session, shop, user, stripe_connected_account_id)
    @checkout_session = checkout_session
    @user = user
    @shop = shop
    @stripe_connected_account_id = stripe_connected_account_id
  end

  def perform
    create_invoice
    create_invoice_items

    # Stripe::Invoice.create({
    #                         customer: checkout_session.customer,
    #                         description: "Invoice for #{user.full_name}"
    #                       },
    #                       stripe_connected_account_header)
  end

  private

  def create_invoice
    # for address get_stripe customer
    @invoice = @user.invoices.build(
      to_email: checkout_session.customer_email,
      to_full_name: @user.full_name,
      account_id: @user.account.id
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
      name: line_item['description'],
      price: line_item['amount_subtotal'],
      qty: 1
    )
    # Stripe::InvoiceItem.create(
    #   {
    #     unit_amount: line_item['amount_subtotal'],
    #     quantity: 1,
    #     description: line_item['description'],
    #     customer: checkout_session.customer,
    #     currency: shop.currency,
    #     tax_rates: applicable_tax_rate_ids
    #   },
    #   stripe_connected_account_header
    # )
  end

  def applicable_tax_rate_ids
    # check if no tax_rate it returns an []
    tax_rates = Stripe::TaxRate.list(
      { active: true },
      { stripe_account: stripe_connected_account_id }
    )['data']
    tax_rates.map do |tax_rate|
      tax_rate.id if tax_rate['country'] == customer_country
    end.compact
  end

  def customer_country
    @customer ||= Stripe::Customer.retrieve(
      checkout_session.customer,
      stripe_connected_account_header
    )
    @customer.address['country']
  end
end
