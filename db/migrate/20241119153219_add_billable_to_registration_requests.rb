class AddBillableToRegistrationRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :registration_requests, :billable_id, :integer
    add_column :registration_requests, :billable_type, :string
    add_index :registration_requests, %i[billable_id billable_type]
  end
end
