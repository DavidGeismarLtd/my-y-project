class AddToOrganizationsQuoteRequests < ActiveRecord::Migration[7.0]
  def change
    add_column :organizations, :allow_quote_requests, :boolean, default: false
  end
end
