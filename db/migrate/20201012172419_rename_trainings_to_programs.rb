class RenameTrainingsToPrograms < ActiveRecord::Migration[6.0]
  def change
    rename_table :trainings, :programs
    rename_table :trainers, :authors
  end
end
