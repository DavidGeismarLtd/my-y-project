class AddDefaultToStatusOpportunities < ActiveRecord::Migration[7.0]
  def change
    change_column_default :opportunities, :status, from: nil, to: 'open'
  end
end
