class AddUpcomingDateToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :upcoming_date, :date
  end
end
