class AddManageWithBudgetToOrganizations < ActiveRecord::Migration[6.1]
  def change
    add_column :organizations, :manage_with_budget, :boolean, default: false
  end
end
