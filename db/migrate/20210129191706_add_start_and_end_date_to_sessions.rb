class AddStartAndEndDateToSessions < ActiveRecord::Migration[6.0]
  def up
    add_column :sessions, :start_date_time, :datetime
    add_column :sessions, :end_date_time, :datetime
    Sessions.all.each do |session|
      session.start_date_time = session.startDate
      session.end_date_time = session.endDate
      session.save!
    end
  end

  def down
    remove_column :sessions, :start_date_time, :datetime
    remove_column :sessions, :end_date_time, :datetime
  end
end
