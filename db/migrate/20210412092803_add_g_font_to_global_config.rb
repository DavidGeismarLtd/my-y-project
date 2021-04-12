class AddGFontToGlobalConfig < ActiveRecord::Migration[6.0]
  def change
    add_column :global_configs, :font_href, :string
    add_column :global_configs, :font_css_rule, :string
  end
end
