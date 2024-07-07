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

  def identify_user_path
    if current_tenant.has_enterprise_features
      select_account_path({ checkout_type:, checkout_mode: })
    else
      new_user_registration_path({ checkout_type:, checkout_mode: })
    end
  end
end
