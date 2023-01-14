class RemoveDurationFromPrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :duration_in_hours
    remove_column :programs, :duration_in_minutes
  end
end
