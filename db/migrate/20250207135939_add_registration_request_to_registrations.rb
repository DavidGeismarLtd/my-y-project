class AddRegistrationRequestToRegistrations < ActiveRecord::Migration[7.0]
  def change
    add_reference :registrations, :registration_request, optional: true, foreign_key: true
  end
end
