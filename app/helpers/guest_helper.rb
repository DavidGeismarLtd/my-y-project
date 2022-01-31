module GuestHelper
  def guest_checkout_path
    case params[:checkout_type]
    when 'direct'
      direct_checkouts_path(continue_as_guest: true, checkout: params[:checkout]&.to_unsafe_h)
    when 'cart'
      cart_checkouts_path(continue_as_guest: true)
    end
  end
end
