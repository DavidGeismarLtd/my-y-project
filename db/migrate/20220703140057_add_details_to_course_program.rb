class AddDetailsToCourseProgram < ActiveRecord::Migration[6.1]
  def change
    add_column :courses, :duration_in_minutes, :integer
    add_column :courses, :duration_in_hours, :integer
    add_reference :courses, :account, index: true
  end
end
