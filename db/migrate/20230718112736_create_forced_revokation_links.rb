class CreateForcedRevokationLinks < ActiveRecord::Migration[7.0]
  def change
    create_table :forced_revokation_links do |t|
      t.references :account, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.datetime :expiration_datetime
      t.integer :required_revokation_count

      t.timestamps
    end
  end
end
