module IdentifyUserSupport
  extend ActiveSupport::Concern
  include IdentifyUserPathSupport

  included do
    skip_before_action :authenticate_user!
    before_action :identify_user
  end

  def identify_user
    return if current_user

    store_user_location!
    redirect_to identify_user_path
  end


  # checkout_type can be 'direct' or 'cart'
  # checkout_mode is based on the acquisition mode of the product
  # these methods must be implemented in the including controller

  def checkout_type
    raise NotImplementedError, 'You must implement the checkout_type method'
  end

  def checkout_mode
    raise NotImplementedError, 'You must implement the checkout_mode method'
  end
end
