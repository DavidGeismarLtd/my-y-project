class AddAppStylesToAccounts < ActiveRecord::Migration[6.0]
  def change
    create_table :app_styles do |t|
      t.string :btn_background_color
      t.string :btn_text_color
      t.string :base_text_color
      t.string :brand_color
      t.string :background_gradient_start
      t.string :background_gradient_end
      t.string :font_href
      t.string :font_css_rule
      t.references :account, null: false, foreign_key: true
      t.timestamps
    end

    ::Account.find_each do |account|
      ::AppStyle.create!(
        account_id: account.id,
        btn_background_color: account.global_config&.btn_background_color,
        btn_text_color: account.global_config&.btn_text_color,
        base_text_color: account.global_config&.base_text_color,
        brand_color: account.global_config&.brand_color,
        background_gradient_start: account.global_config&.background_gradient_start,
        background_gradient_end: account.global_config&.background_gradient_end,
        font_href: account.global_config&.font_href,
        font_css_rule: account.global_config&.font_css_rule,
      )
    end

    remove_column :global_configs, :btn_background_color, :string
    remove_column :global_configs, :btn_text_color, :string
    remove_column :global_configs, :base_text_color, :string
    remove_column :global_configs, :brand_color, :string
    remove_column :global_configs, :background_gradient_start, :string
    remove_column :global_configs, :background_gradient_end, :string
    remove_column :global_configs, :font_href, :string
    remove_column :global_configs, :font_css_rule, :string
  end
end
