class CreateProgramsSkills < ActiveRecord::Migration[6.0]
  def change
    create_table :programs_skills do |t|
      t.references :account, null: false, foreign_key: true
      t.references :program, null: false, foreign_key: true
      t.references :skill, null: false, foreign_key: true
      t.timestamps
    end
  end
end
