class EnsureTablesDrop < ActiveRecord::Migration[7.2]
  def change
    drop_table :addresses if table_exists?(:addresses)
    drop_table :arguments_programs if table_exists?(:arguments_programs)
    drop_table :email_signatures if table_exists?(:email_signatures)
    drop_table :faq_items if table_exists?(:faq_items)
    drop_table :flipper_features if table_exists?(:flipper_features)
    drop_table :flipper_gates if table_exists?(:flipper_gates)
    drop_table :groups if table_exists?(:groups)
    drop_table :legal_notice_acceptances if table_exists?(:legal_notice_acceptances)
    drop_table :payment_links_products if table_exists?(:payment_links_products)
    drop_table :programs if table_exists?(:programs)
    drop_table :prospects if table_exists?(:prospects)
    remove_column :catalogs, :public, :boolean, default: false if column_exists?(:catalogs, :public)
  end
end
