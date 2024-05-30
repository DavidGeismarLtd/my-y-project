class AddRiseupModeToAccount < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :riseup_mode, :string, default: "production"
  end
end
