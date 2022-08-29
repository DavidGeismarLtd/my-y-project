
# frozen_string_literal: true

# TODO: RUN AFTER STRIPE_PRODUCTS_DEPLOYMENT
namespace :invoices do
  desc 'regenerate with correct data'
  task update_with_correct_data: :environment do
    @no_invoice_for_pt = []
    PaymentTransaction.find_each do |pt|
      invoice = pt.invoice
      if pt.invoice.nil?
        puts "pt without invoice #{pt.id}"
        @no_invoice_for_pt.push(pt.id)
        next
      end
      invoice.update(
        total_discount_cents: pt.total_discount_cents,
        total_tax_cents: pt.total_tax_cents,
        total_with_tax_and_discount_cents: pt.total_with_tax_and_discount_cents,
        total_with_tax_cents: pt.total_with_tax_cents,
        total_without_tax_cents: pt.total_without_tax_cents
      )
    end
    puts('-----------------------------')
    puts("invoices without pts (#{@no_invoice_for_pt.count}) : #{@no_invoice_for_pt}")
    puts('-----------------------------')
  end

  desc 'fill product id in invoice item when possible'
  task add_product_id_to_invoice_items: :environment do
    include StripeSupport
    @successes = 0
    @failed_pts = []
    @successfull_pts = []
    Account.find_each do |account|
      puts '--------------------------------------'
      puts "eximining #{account.name}"
      puts '--------------------------------------'
      account.invoices.each do |invoice|
        pt = invoice.payment_transaction
        checkout_session_id = pt.stripe_checkout_session['id']
        mode = checkout_session_id.starts_with?('cs_test') ? 'test' : 'live'
        begin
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
        rescue Stripe::InvalidRequestError => e
          @failed_pts.push(pt.id)
          puts "----------------------------------------------------------------------------"
          puts "#{e.message}"
          puts "pt #{pt.id} checkout session id #{checkout_session_id} could not be found on #{account.stripe_account['id']}"
          puts "----------------------------------------------------------------------------"
          next
        end
        stripe_line_items = checkout_session['line_items']['data']
        puts "----------------------------------------------------------------------------"
        puts "inpecting invoice #{invoice.id}"
        puts "----------------------------------------------------------------------------"
        stripe_line_items.each do |line_item|
          item = invoice.invoice_items.find_by(
            description: line_item['description']
          )
          if item.nil?
            @failed_pts.push(pt.id)
            puts "----------------------------------------------------------------------------"
            puts("couldn't find item with desc #{line_item['description']} for invoice #{invoice.id}")
            puts "----------------------------------------------------------------------------"
            next
          end
          if line_item["price"].nil?
            @failed_pts.push(pt.id)
            puts '---------------------------------------------'
            puts "invoice #{invoice.id}"
            puts 'this line_item doesnt have a price id yet'
            puts '----------------------------------------------'
            next
          end
          product = Product.find_by(stripe_product_id: line_item["price"]["product"]["id"])

          if product.nil?
            @failed_pts.push(pt.id)
            puts "----------------------------------------------------------------------------"
            puts("couldn't find product with stripe_product_id #{line_item["price"]["product"]["id"]} for invoice #{invoice.id}")
            puts "----------------------------------------------------------------------------"
            next
          end
          item.update!(
            product_id: product.id
          )
          @successes += 1
          puts "invoice #{invoice.id} item #{item.id} was successfully updated"
        end
        puts "inpecting pt #{pt.id}"
        PdfCreationService.call(
          invoice.reload,
          'invoices/show.html.erb'
        )
        @successfull_pts.push(pt.id)
      end
      puts '--------------------------------------'
      puts "finished #{account.name}"
      puts '--------------------------------------'
    end
    puts '--------------------------------------'
    puts "#{@successes} items successfully updated"
    puts '--------------------------------------'
    puts "failed pts (#{@failed_pts.count}) #{@failed_pts}"
    puts '--------------------------------------'
    puts '--------------------------------------'
    puts "successfull pts (#{@successfull_pts.count}) #{@successfull_pts} "
    puts '--------------------------------------'
    # diff = PaymentTransaction.find(@failed_pts.uniq) - failed_test_pts
    # puts ''
    # failed_test_pts = PaymentTransaction.find(@failed_pts.uniq).select do |pt|
    #   pt.stripe_checkout_session["id"].starts_with?("cs_test")
    # end
    # failed_test_pts.each(&:destroy)
  end
end
