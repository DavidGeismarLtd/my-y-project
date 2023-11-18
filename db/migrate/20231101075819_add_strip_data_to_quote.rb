class AddStripDataToQuote < ActiveRecord::Migration[7.0]
  def change
    # add jsonb column
    add_column :quotes, :stripe_data, :jsonb, default: {}
    add_column :quotes, :status, :string
  end
end
