class AddGrantedAtRevokedAtStatus < ActiveRecord::Migration[6.1]
  def change
    add_column :registrations, :granted_at, :datetime
    add_column :registrations, :revoked_at, :datetime
    add_column :registrations, :access_status, :string
    add_index :registrations, [:learning_item_type, :learning_item_id, :user_id], unique: true, name: 'index_registrations_on_user_and_learning_item'


    Registration.find_each do |registration|
      registration.granted_at = registration.created_at
      registration.save
    end
  end
end
