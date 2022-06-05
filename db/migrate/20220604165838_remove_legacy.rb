class RemoveLegacy < ActiveRecord::Migration[6.1]
  def change
    remove_column :arguments_argumentables, :program_id
    remove_column :registrations, :session_id
    remove_column :learning_items_skills, :program_id
    drop_table :languages_programs
    drop_table :recommendable_programs_recommended_programs
  end
end
