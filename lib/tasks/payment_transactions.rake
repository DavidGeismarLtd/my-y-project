namespace :payment_transactions do
  desc 'regenerate_invoices'
  task :regenerate_invoices, %i[account_name] => [:environment] do |_task, args|
    account = Account.find_by_name(args[:account_name])
    RegenerateInvoicesForAccountJob.perform_later(
      account.id
    )
  end

  desc 'fix payment transactions without organization id'
  task fix_payment_transactions_without_organization_id: :environment do
    PaymentTransaction.joins(:user).where(user: { type: 'OrganizationOwner'}, organization_id: nil).each do |pt|
      pt.organization = pt.user.organization
      pt.save
    end
  end

  desc 'add mode to PTs'
  # after this we can just delete the remaining payment_transactions
  task add_mode: :environment do
    PaymentTransaction.find_each do |pt|
      pt.mode = pt.stripe_checkout_session['id'].start_with?('cs_live') ? 'live' : 'test'
      pt.save(validate: false)
    end
  end

  desc 'fix payment transaction without users'
  # after this we can just delete the remaining payment_transactions
  task fix_payment_transactions_without_users: :environment do
    PaymentTransaction.where(user_id: nil).each do |pt|
      customer_email = pt.stripe_checkout_session['customer_email']
      customer = Customer.find_by(email: customer_email)
      next unless customer

      pt.user_id = customer.id
      pt.save(validate: false)
    end
  end

  desc 'migrate financial data'
  task migrate_financial_data: :environment do
    PaymentTransaction.find_each do |pt|
      pt.total_discount_cents = pt.stripe_checkout_session['total_details']['amount_discount'].to_i
      # subtotal is the total amount with tax here as so far tax was included
      pt.total_with_tax_cents = pt.stripe_checkout_session['amount_subtotal'].to_i
      # amount total includes tax and discount at stripe
      pt.total_with_tax_and_discount_cents = pt.stripe_checkout_session['amount_total'].to_i
      pt.total_tax_cents = pt.stripe_checkout_session['total_details']['amount_tax'].to_i
      # total without tax is amount_subtotal - tax
      pt.total_without_tax_cents = pt.stripe_checkout_session['amount_subtotal'].to_i - pt.stripe_checkout_session['total_details']['amount_tax'].to_i
      pt.save(validate: false)
    end
  end

  desc 'migrate stripe_checkout_id'
  task migrate_stripe_checkout_id: :environment do
    PaymentTransaction.find_each do |pt|
      pt.stripe_checkout_session_id = pt.stripe_checkout_session['id']
      pt.save(validate: false)
    end
  end
end
