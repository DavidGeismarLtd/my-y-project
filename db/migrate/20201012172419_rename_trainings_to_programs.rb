class RenameTrainingsToPrograms < ActiveRecord::Migration[6.0]
  def change
    rename_table :programs, :programs
    rename_table :authors, :authors
  end
end
