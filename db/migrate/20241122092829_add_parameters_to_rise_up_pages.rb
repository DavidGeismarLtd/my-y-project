class AddParametersToRiseUpPages < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_custom_headers, :full_width, :boolean, default: false
    add_column :rise_up_custom_headers, :hide_breadcrumb, :boolean, default: false
    add_column :rise_up_custom_headers, :open_in_new_window, :boolean, default: false
  end
end
