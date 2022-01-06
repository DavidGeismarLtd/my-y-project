class AddManyProgramRecommandations < ActiveRecord::Migration[6.1]
  def change
    create_table :programs_program_recommandations do |t|
      t.references :program, null: false, foreign_key: true
      t.integer :program_recommendation_id, null: false, foreign_key: true
      t.timestamps
    end
    Program.find_each do |program|
      binding.pry
      program.program_recommendations << program.program_recommandation if program.program_recommandation
      program.save!
    end
  end
end
