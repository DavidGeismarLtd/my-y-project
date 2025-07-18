module IdentifyUserSupport
  extend ActiveSupport::Concern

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

  def identify_user_path
    if current_tenant.b2c_only?
      new_user_registration_path({ checkout_type:, checkout_mode: })
    elsif current_tenant.b2b_only?
      new_organization_path({ checkout_type:, checkout_mode: })
    else
      select_account_path({ checkout_type:, checkout_mode: })
    end
  end
end