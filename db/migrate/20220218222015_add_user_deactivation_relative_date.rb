class AddUserDeactivationRelativeDate < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :user_deactivation_period_in_days, :integer
  end
end
