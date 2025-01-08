class AddLmsSuspensionDateToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :lms_suspension_date, :datetime
  end
end
