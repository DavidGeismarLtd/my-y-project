class AddManyProgramRecommandations < ActiveRecord::Migration[6.1]
  def change
    create_table :recommendable_programs_recommended_programs do |t|
      t.integer :recommendable_program_id, null: false, foreign_key: true
      t.integer :recommended_program_id, null: false, foreign_key: true
      t.timestamps
    end
    add_index :recommendable_programs_recommended_programs, [:recommendable_program_id, :recommended_program_id], unique: true, name: 'recommendable_recommended_programs'
    # Program.find_each do |program|
    #   program.recommended_programs << Program.find(program.program_recommandation_id)  if Program.find_by(id: program.program_recommandation_id)
    #   program.save(validate: false)
    # end
  end
end
