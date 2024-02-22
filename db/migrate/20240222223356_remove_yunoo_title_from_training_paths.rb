class RemoveYunooTitleFromTrainingPaths < ActiveRecord::Migration[7.0]
  def change
    remove_column :rise_up_training_paths, :yunoo_title, :string
    remove_column :rise_up_trainings, :yunoo_title, :string
    remove_column :moodle_courses, :yunoo_title, :string
  end
end
