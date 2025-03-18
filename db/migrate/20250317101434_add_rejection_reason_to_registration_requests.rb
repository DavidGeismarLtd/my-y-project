class AddRejectionReasonToRegistrationRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :registration_requests, :rejection_reason, :text
  end
end
