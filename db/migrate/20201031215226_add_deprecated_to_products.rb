class AddDeprecatedToProducts < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :deprecated, :boolean, default: false
  end
end
