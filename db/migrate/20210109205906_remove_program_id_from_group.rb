class RemoveProgramIdFromGroup < ActiveRecord::Migration[6.0]
  def change
    remove_reference :groups, :program, index: true
  end
end
