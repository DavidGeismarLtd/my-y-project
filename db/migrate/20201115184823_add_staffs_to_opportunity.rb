class AddStaffsToOpportunity < ActiveRecord::Migration[6.0]
  def change
    add_column :opportunities, :staffs, :string
  end
end
