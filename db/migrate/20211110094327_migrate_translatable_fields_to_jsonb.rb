class MigrateTranslatableFieldsToJsonb < ActiveRecord::Migration[6.0]
  # dont forget to dump the editable_fields_table to rerun script to populate jsonb
  def change
    remove_column :editable_fields, :value
    add_column :editable_fields, :value, :jsonb, default: {}
  end
end
