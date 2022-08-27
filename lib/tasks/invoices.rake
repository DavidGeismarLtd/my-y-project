
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :invoices do
  desc 'regenerate with correct data'
  task update_with_correct_data: :environment do
    Account.find_each do |account|
      PaymentTransaction.find_each do |pt|
        invoice = pt.invoice
        invoice.update(
          total_discount_cents: pt.total_discount_cents,
          total_tax_cents: pt.total_tax_cents,
          total_with_tax_and_discount_cents: pt.total_with_tax_and_discount_cents,
          total_with_tax_cents: pt.total_with_tax_cents,
          total_without_tax_cents: pt.total_without_tax_cents
        )
      end
    end
  end

  desc 'fill product id in invoice item when possible'
  task add_product_id_to_invoice_items: :environment do
    include StripeSupport
    Account.find_each do |account|
      account.invoices.each do |invoice|
        pt = invoice.payment_transaction
        checkout_session_id = pt.stripe_checkout_session['id']
        mode = checkout_session_id.starts_with?('cs_test') ? 'test' : 'live'
        checkout_session = Stripe::Checkout::Session.retrieve(
          {
            id: checkout_session_id,
            expand: %w[
              line_items.data.price.product
              customer
              payment_intent
              line_items.data.discounts
            ]
          },
          {
            stripe_account: account.stripe_account['id'],
            api_key: stripe_platform_secret_key(account, mode)
          }
        )
        stripe_line_items = checkout_session['line_items']['data']
        "inpecting invoice #{invoice.id}"
        stripe_line_items.each do |line_item|
          item = invoice.invoice_items.find_by(
            description: line_item['description']
          )
          if item.nil?
            puts("couldn't find item with desc #{line_item['description']} for invoice #{invoice.id}")
            next
          end
          product = Product.find_by(stripe_product_id: line_item["product"]["id"])

          if product.nil?
            puts("couldn't find product with stripe_product_id #{line_item["product"]["id"]} for invoice #{invoice.id}")
            next
          end
          item.update!(
            product_id: product.id
          )
        end
      end
    end
  end
end
