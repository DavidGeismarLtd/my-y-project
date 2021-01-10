class AddProgramToGroup < ActiveRecord::Migration[6.0]
  def change
    add_reference :groups, :program, index: true
  end
end
