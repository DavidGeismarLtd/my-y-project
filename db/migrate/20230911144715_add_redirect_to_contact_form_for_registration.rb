class AddRedirectToContactFormForRegistration < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :redirect_to_contact_form_for_registration, :boolean, default: false
    # Product.where(acquisition_mode: 'training_request').find_each do |product|
    #   product.skip_sync_payment_processor = true
    #   product.update(redirect_to_contact_form_for_registration: true, acquisition_mode: 'payment')
    # end
  end
end
