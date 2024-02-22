class FixNotNullConstraintsForProduct < ActiveRecord::Migration[7.0]
  def change
    remove_column :products, :only_show_in_available_languages, :boolean

    change_column_null :products, :display_image, false, false
    change_column_default :products, :display_image, true

    change_column_null :products, :is_published, false, false
    change_column_default :products, :is_published, false

    change_column_null :products, :redirect_to_contact_form_for_registration, false, false
    change_column_default :products, :redirect_to_contact_form_for_registration, false

    change_column_null :products, :quote_request, false, false
    change_column_default :products, :quote_request, false

    change_column_null :products, :allow_online_payment, false, false
    change_column_default :products, :allow_online_payment, false

    change_column_null :products, :show_price_details, false, false
    change_column_default :products, :show_price_details, false
  end
end
