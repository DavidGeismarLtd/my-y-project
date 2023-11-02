class AddInvoiceToStripeEvents < ActiveRecord::Migration[7.0]
  def change
    add_reference :stripe_events, :invoice, foreign_key: true, null: true
  end
end
