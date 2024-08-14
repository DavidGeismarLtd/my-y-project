class AddSlugToLearningItems < ActiveRecord::Migration[7.0]
  def change
    # add slug to all models that include LearningItemSupport
    add_column :rise_up_trainings, :slug, :string
    add_column :rise_up_training_paths, :slug, :string
    add_column :rise_up_groups, :slug, :string
    add_column :rise_up_sessions, :slug, :string
    add_column :rise_up_session_groups, :slug, :string
    add_column :three_sixty_learning_programs, :slug, :string
    add_column :three_sixty_learning_paths, :slug, :string
    add_column :three_sixty_learning_courses, :slug, :string
    add_column :three_sixty_learning_groups, :slug, :string
    add_column :three_sixty_learning_path_sessions, :slug, :string
    add_column :three_sixty_learning_sessions, :slug, :string
    add_column :moodle_groups, :slug, :string
    add_column :moodle_tenants, :slug, :string

    # add unique index to all models that include LearningItemSupport
    add_index :rise_up_trainings, [:slug, :account_id], unique: true, name: 'index_rise_up_trainings_on_slug_and_account_id'
    add_index :rise_up_training_paths, [:slug, :account_id], unique: true, name: 'index_rise_up_training_paths_on_slug_and_account_id'
    add_index :rise_up_groups, [:slug, :account_id], unique: true, name: 'index_rise_up_groups_on_slug_and_account_id'
    add_index :rise_up_sessions, [:slug, :account_id], unique: true, name: 'index_rise_up_sessions_on_slug_and_account_id'
    add_index :rise_up_session_groups, [:slug, :account_id], unique: true, name: 'index_rise_up_session_groups_on_slug_and_account_id'
    add_index :three_sixty_learning_programs, [:slug, :account_id], unique: true, name: 'index_tsl_programs_on_slug_and_account_id'
    add_index :three_sixty_learning_paths, [:slug, :account_id], unique: true, name: 'index_tsl_paths_on_slug_and_account_id'
    add_index :three_sixty_learning_groups, [:slug, :account_id], unique: true, name: 'index_tsl_groups_on_slug_and_account_id'
    add_index :three_sixty_learning_path_sessions, [:slug, :account_id], unique: true, name: 'index_tsl_path_sessions_on_slug_and_account_id'
    add_index :three_sixty_learning_sessions, [:slug, :account_id], unique: true, name: 'index_tsl_sessions_on_slug_and_account_id'
    add_index :moodle_groups, [:slug, :account_id], unique: true, name: 'index_moodle_groups_on_slug_and_account_id'
    add_index :moodle_tenants, [:slug, :account_id], unique: true, name: 'index_moodle_tenants_on_slug_and_account_id'
    # generate slugs for all models that include LearningItemSupport just save each


    # RiseUp::Training.find_each do |training|
    #   training.save
    # end

    # RiseUp::TrainingPath.find_each do |training_path|
    #   training_path.save
    # end

    # RiseUp::Group.find_each do |group|
    #   group.save
    # end

    # RiseUp::Session.find_each do |session|
    #   session.save
    # end

    # RiseUp::SessionGroup.find_each do |session_group|
    #   session_group.save
    # end


    # ThreeSixtyLearning::Program.find_each do |program|
    #   program.save
    # end

    # ThreeSixtyLearning::Path.find_each do |path|
    #   path.save
    # end

    # ThreeSixtyLearning::PathSession.find_each do |path_session|
    #   path_session.save
    # end

    # ThreeSixtyLearning::Session.find_each do |session|
    #   session.save
    # end
  end
end
