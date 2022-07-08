class CreateRefunds < ActiveRecord::Migration[6.1]
  def change
    create_table :refunds do |t|
      t.references :account, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :payment_transaction, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.jsonb :stripe_refund, null: false, default: '{}'
    end
    add_reference :refunds, :learning_item, polymorphic: true, index: true

  end
end
