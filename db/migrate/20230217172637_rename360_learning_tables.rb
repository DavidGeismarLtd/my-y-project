class Rename360LearningTables < ActiveRecord::Migration[7.0]
  def change
    # rename_index :custom_fields, "index_custom_fields_on_account_id", "index_360_l_custom_fields_on_lms_id_and_account_id"
    remove_index :custom_fields, [:lms_id, :account_id]
    rename_table :custom_fields, :three_sixty_learning_custom_fields
    add_index :three_sixty_learning_custom_fields, [:lms_id, :account_id], unique: true, name: "index_360_custom_fields_on_lms_id_and_account_id"
    # TODO change the index
    # execute "ALTER TABLE custom_fields RENAME TO three_sixty_learning_custom_fields"
    rename_table :courses, :three_sixty_learning_courses
    # execute "ALTER TABLE courses_programs RENAME TO three_sixty_learning_courses_programs"
    # rename_index :courses_programs, "index_courses_programs_on_account_id", "index_360l_courses_360l_programs_on_account_id"
    remove_index :courses_programs, :account_id
    remove_index :courses_programs, :course_id
    remove_index :courses_programs, :program_id
    rename_table :courses_programs, :three_sixty_learning_courses_programs
    add_index :three_sixty_learning_courses_programs, :account_id, name: "index_360_courses_programs_on_account_id"
    add_index :three_sixty_learning_courses_programs, :course_id, name: "index_360_courses_programs_on_course_id"
    add_index :three_sixty_learning_courses_programs, :program_id, name: "index_360_courses_programs_on_program_id"
    rename_table :paths, :three_sixty_learning_paths
    rename_table :programs, :three_sixty_learning_programs
    rename_table :groups, :three_sixty_learning_groups
    rename_table :skills, :three_sixty_learning_skills
    rename_table :sessions, :three_sixty_learning_sessions
    rename_table :path_sessions, :three_sixty_learning_path_sessions
  end
end
