class CreateTrainingBudgetTransactions < ActiveRecord::Migration[6.1]
  def change
    create_table :training_budget_transactions do |t|
      t.references :account
      t.references :organization
      t.references :payment_transaction
      t.monetize :total
    end
  end
end
