class AddSourceToRegistrations < ActiveRecord::Migration[7.2]
  def change
    add_column :registrations, :source, :string, null: false, default: "rum"
  end
end
