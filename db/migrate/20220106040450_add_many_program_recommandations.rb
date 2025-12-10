class AddManyProgramRecommandations < ActiveRecord::Migration[6.1]
  def change
    create_table :recommendable_programs_recommended_programs do |t|
      t.integer :recommendable_program_id, null: false, foreign_key: true
      t.integer :recommended_program_id, null: false, foreign_key: true
      t.timestamps
    end
    add_index :recommendable_programs_recommended_programs, [:recommendable_program_id, :recommended_program_id], unique: true, name: 'recommendable_recommended_programs'
  end
end
