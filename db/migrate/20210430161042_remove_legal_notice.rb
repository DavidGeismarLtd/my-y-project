class RemoveLegalNotice < ActiveRecord::Migration[6.0]
  def change
    drop_table :legal_notice_acceptances
    drop_table :prospects
    drop_table :invoices
    drop_table :opportunities
    remove_column :users, :sellsy_contact_id
    remove_column :users, :sellsy_client_id
    remove_column :products, :sellsy_catalog_item_id, :string
  end
end
