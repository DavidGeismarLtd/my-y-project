class AddLmsTypeToAccounts < ActiveRecord::Migration[7.0]
  def change
    add_column :accounts, :lms_type, :string
    Account.find_each do |account|
      account.lms_type = 'three_sixty_learning'
      account.save
    end
  end
end
