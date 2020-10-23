module CheckoutHelper
  def checkout_button_class
    current_user ? 'checkout-button' : ''
  end

  def checkout_button_path
    current_user ? '#' : new_session_path(resource_name)
  end
end
