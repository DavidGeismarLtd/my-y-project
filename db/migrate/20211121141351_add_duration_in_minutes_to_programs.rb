class AddDurationInMinutesToPrograms < ActiveRecord::Migration[6.1]
  def change
    add_column :programs, :duration_in_minutes, :integer, default: 0
    change_column_default :programs, :duration_in_hours, 0
  end
end
