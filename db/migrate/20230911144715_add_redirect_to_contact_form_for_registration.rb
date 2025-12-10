class AddRedirectToContactFormForRegistration < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :redirect_to_contact_form_for_registration, :boolean, default: false
  end
end
