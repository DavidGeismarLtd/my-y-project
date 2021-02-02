class RemoveProgramFromRegistrations < ActiveRecord::Migration[6.0]
  def change
    remove_column :registrations, :program_id
    remove_column :registrations, :start_date
    remove_column :registrations, :end_date
  end
end
