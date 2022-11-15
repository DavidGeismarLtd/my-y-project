class AddStartDateEndDateToSessions < ActiveRecord::Migration[6.1]
  def change
     add_column :sessions, :start_date, :datetime
     add_column :sessions, :end_date, :datetime
  end
end
