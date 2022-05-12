class CreateOrganizations < ActiveRecord::Migration[6.1]
  def change
    create_table :organizations do |t|
      t.references :organization_owner
      t.string :name
      t.integer :learners_count
      t.string :phone
      t.text :message
      t.timestamps
    end

    create_table :organization_credits do |t|
      t.references :user
      t.references :organization
      t.references :learning_item, polymorphic: true, index: false
      t.references :payment_transaction, foreign_key: true
      t.references :product
      t.string :status, default: 'valid'
      t.timestamps
    end

    add_reference :users, :organization, index: true
    add_reference :registrations, :organization, index: true
  end
end
