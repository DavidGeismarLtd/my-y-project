module CheckoutHelper
  def ready_to_checkout?
    current_user&.address&.present? || false
  end
end
