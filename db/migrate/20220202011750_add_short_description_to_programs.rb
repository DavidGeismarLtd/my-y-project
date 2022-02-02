class AddShortDescriptionToPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :short_description, :string
    add_column :programs, :best_seller_tag, :boolean
  end
end
