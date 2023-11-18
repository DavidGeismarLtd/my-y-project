class AddQuoteRequestToProduct < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :quote_request, :boolean, default: false
  end
end
