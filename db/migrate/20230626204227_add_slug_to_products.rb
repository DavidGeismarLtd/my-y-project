class AddSlugToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :slug, :string
    # add unique index on slug and account_id
    add_index :products, %i[slug account_id], unique: true
  end
end
