class RemoveOrderAndDpcNumberFromPrograms < ActiveRecord::Migration[6.0]
  def change
    remove_column :programs, :dpc_number
    remove_column :programs, :position
  end
end
