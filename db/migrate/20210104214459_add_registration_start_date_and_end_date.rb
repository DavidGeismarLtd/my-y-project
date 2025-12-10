class AddRegistrationStartDateAndEndDate < ActiveRecord::Migration[6.0]
  def change
    add_column :registrations, :start_date, :datetime
    # the end_date can be null as it will end when the 360Learning group session will end
    add_column :registrations, :end_date, :datetime

    # the start_date is compulsory
    change_column_null :registrations, :start_date, false
  end
end
