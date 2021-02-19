module CheckoutHelper
  def ready_to_checkout?
    true
    # current_user&.address&.present? || false
  end
end
