class RemoveNotNullConstraintForStripeAccountLink < ActiveRecord::Migration[7.0]
  def change
    change_column_null :global_configs, :stripe_account_link, true
  end
end
