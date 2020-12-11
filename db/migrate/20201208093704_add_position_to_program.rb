class AddPositionToProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :position, :integer, default: nil
  end
end
