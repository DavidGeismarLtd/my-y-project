class AddDataToOpportunities < ActiveRecord::Migration[7.0]
  def change
    add_column :opportunities, :data, :jsonb, default: {}
    change_column_default :opportunities, :status, from: nil, to: 'pending'
    change_column_null :opportunities, :status, false
  end
end
