class CreateRiseUpPartners < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_partners do |t|
      t.string :slug
      t.string :lms_id
      t.string :lms_name
      t.jsonb :lms_data
      t.string :lifecycle, default: 'live'
      t.string :color
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end

    add_index :rise_up_partners, [:lms_id, :account_id], unique: true
  end
end