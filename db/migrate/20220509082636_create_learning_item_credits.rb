class CreateLearningItemCredits < ActiveRecord::Migration[6.1]
  def change
    create_table :business_credits do |t|
      t.references :user
      t.references :learning_item, polymorphic: true, index: false
      t.references :payment_transaction, foreign_key: true
      t.references :product
      t.string :status, default: 'valid'
      t.timestamps
    end
  end
end
