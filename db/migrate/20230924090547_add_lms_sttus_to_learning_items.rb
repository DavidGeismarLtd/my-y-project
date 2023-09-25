class AddLmsSttusToLearningItems < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :lifecycle, :string, default: 'live'
    add_column :moodle_sections, :lifecycle, :string, default: 'live'
    add_column :moodle_modules, :lifecycle, :string, default: 'live'
    add_column :moodle_groups, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_programs, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_paths, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_sessions, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_groups, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_courses, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_path_sessions, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_steps, :lifecycle, :string, default: 'live'
    add_column :three_sixty_learning_custom_fields, :lifecycle, :string, default: 'live'
    add_column :rise_up_trainings, :lifecycle, :string, default: 'live'
    add_column :rise_up_groups, :lifecycle, :string, default: 'live'
    add_column :rise_up_modules, :lifecycle, :string, default: 'live'
    add_column :rise_up_training_paths, :lifecycle, :string, default: 'live'
    add_column :rise_up_sessions, :lifecycle, :string, default: 'live'
    add_column :rise_up_session_groups, :lifecycle, :string, default: 'live'
    add_column :rise_up_custom_fields, :lifecycle, :string, default: 'live'
  end
end
