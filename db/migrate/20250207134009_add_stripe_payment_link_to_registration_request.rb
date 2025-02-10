class AddStripePaymentLinkToRegistrationRequest < ActiveRecord::Migration[7.0]
  def change
    add_column :registration_requests, :stripe_payment_link_data, :jsonb, default: {}
  end
end
