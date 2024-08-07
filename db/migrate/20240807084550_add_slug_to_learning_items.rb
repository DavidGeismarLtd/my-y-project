class AddSlugToLearningItems < ActiveRecord::Migration[7.0]
  def change
    # add slug to all models that include LearningItemSupport
    add_column :rise_up_trainings, :slug, :string
    add_column :rise_up_training_paths, :slug, :string
    add_column :rise_up_groups, :slug, :string
    add_column :rise_up_modules, :slug, :string
    add_column :rise_up_sessions, :slug, :string
    add_column :rise_up_session_groups, :slug, :string
    add_column :rise_up_custom_fields, :slug, :string
    add_column :three_sixty_learning_programs, :slug, :string
    add_column :three_sixty_learning_paths, :slug, :string
    add_column :three_sixty_learning_courses, :slug, :string
    add_column :three_sixty_learning_path_sessions, :slug, :string
    add_column :three_sixty_learning_custom_fields, :slug, :string
    add_column :three_sixty_learning_sessions, :slug, :string
    add_column :moodle_modules, :slug, :string
    add_column :moodle_sections, :slug, :string

  end
end
