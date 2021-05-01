class RemoveTicketFieldUnecessary < ActiveRecord::Migration[6.0]
  def change
    remove_column :tickets, :company_name
    remove_column :tickets, :required_expertise
    remove_column :tickets, :phone_number
    rename_column :app_styles, :brand_color, :callback_modal_background
  end
end
