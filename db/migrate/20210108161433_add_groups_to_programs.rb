class AddGroupsToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_reference :programs, :group, index: true
  end
end
