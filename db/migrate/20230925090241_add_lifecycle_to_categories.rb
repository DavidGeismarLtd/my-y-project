class AddLifecycleToCategories < ActiveRecord::Migration[7.0]
  def change
    add_column :categories, :lifecycle, :string, default: 'active'
  end
end
