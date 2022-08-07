namespace :payment_transactions do
  desc 'migrate stripe_checkout_id'
  task migrate_stripe_checkout_id: :environment do
    PaymentTransaction.find_each do |pt|
      pt.stripe_checkout_session_id = pt.stripe_checkout_session['id']
      pt.save(validate: false)
    end
  end
end
