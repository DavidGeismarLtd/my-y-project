class AddSlugToMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :slug, :string
    add_index :moodle_courses, [:slug, :account_id], unique: true, name: 'index_moodle_courses_on_slug_and_account_id'
  end
end
