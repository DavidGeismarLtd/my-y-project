class CreateProgramGoals < ActiveRecord::Migration[6.0]
  def change
    create_table :program_goals do |t|
      t.string :description
      t.references :program, null: false, foreign_key: true
      t.timestamps
    end
  end
end
