class CreateTableRiseUpProductsSessionGroups < ActiveRecord::Migration[7.0]
  def change
    create_table :rise_up_products_session_groups do |t|
      t.belongs_to :account
      t.belongs_to :product
      t.belongs_to :rise_up_session_group, index: { name: 'index_table_rise_up_products_session_groups_on_session_group_id'}
    end
  end
end
