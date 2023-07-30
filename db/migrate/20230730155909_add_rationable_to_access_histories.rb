class AddRationableToAccessHistories < ActiveRecord::Migration[7.0]
  def change
    AccessHistory.status_revoked.update_all(rationale: 'subscription_canceled')
    AccessHistory.status_granted.update_all(rationale: 'item_purchased')
  end
end
