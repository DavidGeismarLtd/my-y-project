class AddDpcNumberToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :dpc_number, :string
  end
end
