class AddPositionToEntities < ActiveRecord::Migration[7.0]
  def change
    add_column :entities, :position, :integer
  end
end
