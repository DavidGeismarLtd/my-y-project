class CreateLearningItemCredits < ActiveRecord::Migration[6.1]
  def change
    create_table :business_managers_learning_item_credits do |t|
      t.references :user
      t.references :learning_item, polymorphic: true, index: false
      t.references :payment_transaction, foreign_key: true, index: { name: "credit_payment_transaction" }
      t.references :product
      t.string :status, default: 'valid'
      t.timestamps
    end
  end
end
