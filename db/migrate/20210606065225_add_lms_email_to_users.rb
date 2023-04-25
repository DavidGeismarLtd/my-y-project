class AddLmsEmailToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :lms_email, :string
    # User.find_each do |user|
    #   user.lms_email = user.email
    #   user.save
    # end
  end
end
