class AddBillableKindToQuotes < ActiveRecord::Migration[7.0]
  def change
    add_column :quotes, :billable_kind, :string, default: 'individual'
  end
end
