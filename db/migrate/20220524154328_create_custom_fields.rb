class CreateCustomFields < ActiveRecord::Migration[6.1]
  def change
    create_table :custom_fields do |t|
      t.references :account
      t.jsonb :lms_data, null: false, default: '{}'
    end
  end
end
