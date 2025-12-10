class AddLmsEmailToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :lms_email, :string

  end
end
