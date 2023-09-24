class AddDurationInMinutesToMoodleSections < ActiveRecord::Migration[7.0]
  def change
    add_column :moodle_sections, :duration_in_minutes, :integer, default: 0
  end
end
