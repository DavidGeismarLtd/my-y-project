class RemoveProgramRecommandation < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :program_recommandation_id
  end
end
