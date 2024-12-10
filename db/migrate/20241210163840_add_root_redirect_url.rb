class AddRootRedirectUrl < ActiveRecord::Migration[7.0]
  def change
    add_column :global_configs, :root_redirect_url, :string
  end
end
