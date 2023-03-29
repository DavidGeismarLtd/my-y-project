class ReworkCategories < ActiveRecord::Migration[7.0]
  def change
    add_column :categories, :lms_source, :string
    add_column :categories, :lms_data, :jsonb, null: false, default: '{}'
    add_column :categories, :lms_id, :string
  end
end
