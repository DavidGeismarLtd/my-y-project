class AddToFullNameToQuote < ActiveRecord::Migration[7.0]
  def change
    add_column :quotes, :to_full_name, :string
  end
end
