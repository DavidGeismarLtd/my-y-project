class RenameEnableBudgetMode < ActiveRecord::Migration[6.1]
  def change
    rename_column :organizations, :enable_budget_mode, :allow_buy_budget
  end
end
