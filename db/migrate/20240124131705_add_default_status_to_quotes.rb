class AddDefaultStatusToQuotes < ActiveRecord::Migration[7.0]
  def change
    change_column_default :quotes, :status, from: nil, to: :draft
  end
end
