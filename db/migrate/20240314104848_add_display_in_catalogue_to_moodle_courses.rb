class AddDisplayInCatalogueToMoodleCourses < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_courses, :display_in_catalog, :boolean, default: true
  end
end
