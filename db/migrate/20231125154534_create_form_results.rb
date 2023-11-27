class CreateFormResults < ActiveRecord::Migration[7.0]
  def change
    create_table :form_results do |t|
      t.references :account, null: false, foreign_key: true
      t.references :form, null: false, foreign_key: true
      t.jsonb :data

      t.timestamps
    end
  end
end
