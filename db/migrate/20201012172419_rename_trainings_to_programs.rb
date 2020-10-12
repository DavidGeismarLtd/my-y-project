class RenameProgramsToPrograms < ActiveRecord::Migration[6.0]
  def change
    rename_table :programs, :programs
    rename_table :trainers, :authors
  end
end
