class RemoveManageWithBudgetToOrganizations < ActiveRecord::Migration[6.1]
  def change
    remove_column :organizations, :manage_with_budget
  end
end
