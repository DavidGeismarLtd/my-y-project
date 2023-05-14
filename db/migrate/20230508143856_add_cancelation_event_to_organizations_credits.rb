class AddCancelationEventToOrganizationsCredits < ActiveRecord::Migration[7.0]
  def change
    add_reference :organization_credits, :cancelation_event, foreign_key: { to_table: :stripe_events }, optional: true
    add_column :organization_credits, :canceled_at, :datetime
  end
end
