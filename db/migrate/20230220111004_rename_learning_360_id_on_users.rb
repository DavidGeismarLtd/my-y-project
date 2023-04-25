class RenameLearning360IdOnUsers < ActiveRecord::Migration[7.0]
  def change
    rename_column :users, :learning_360_id, :lms_id
    rename_column :users, :learning_360_creation_status, :lms_creation_status
    # User.find_by(id: 2988)&.destroy
    # User.find_by(id: 4272)&.destroy
    add_index :users, [:lms_id, :account_id], unique: true

    # merge user 4272 and 2723 then destroy one of them
    # User.select(:lms_id, :id, :email).group(:lms_id).having("count(*) > 1").pluck(:lms_id)

  end
end
