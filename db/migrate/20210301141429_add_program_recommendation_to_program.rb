class AddProgramRecommendationToProgram < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :program_recommandation_id, :integer
    add_index :programs, :program_recommandation_id
  end
end
