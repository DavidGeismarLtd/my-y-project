class CreateRiseUpCustomHeaders < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_custom_headers do |t|
      t.references :account, null: false, foreign_key: true
      t.string :embedded_url, null: false
      t.string :tab_name, null: false
      t.string :lms_name
      t.jsonb :lms_data, null: false, default: '{}'
      t.string :lms_id, null: false
      t.string :slug
      t.index %i[lms_id account_id], unique: true
      t.index :lms_data, using: :gin
      t.index %i[slug account_id], unique: true
      t.string :lifecycle, default: 'live'
      t.string :kind, :string, default: 'standalone', null: false
      # account ref
      t.timestamps
    end
  end
end
