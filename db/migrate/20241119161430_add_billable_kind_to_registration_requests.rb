class AddBillableKindToRegistrationRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :registration_requests, :billable_kind, :string, default: 'individual'
  end
end
