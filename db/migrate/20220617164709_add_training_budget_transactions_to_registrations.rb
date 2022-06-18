class AddTrainingBudgetTransactionsToRegistrations < ActiveRecord::Migration[6.1]
  def change
    add_reference :registrations, :training_budget_transaction, index: true
  end
end
