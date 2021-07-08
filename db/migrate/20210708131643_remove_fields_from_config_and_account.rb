class RemoveFieldsFromConfigAndAccount < ActiveRecord::Migration[6.0]
  def change
    remove_column :accounts, :payment_config, :jsonb
    remove_column :accounts, :current_month_revenue, :integer
    remove_column :accounts, :total_revenue, :integer
    remove_column :global_configs, :shop_currency, :string
    remove_column :global_configs, :locale, :string
  end
end
