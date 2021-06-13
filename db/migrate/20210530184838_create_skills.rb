class CreateSkills < ActiveRecord::Migration[6.0]
  def change
    create_table :skills do |t|
      t.references :account, null: false, foreign_key: true
      t.jsonb :lms_data, null: false, default: '{}'
      t.index :lms_data, using: :gin
      t.timestamps
    end
  end
end
