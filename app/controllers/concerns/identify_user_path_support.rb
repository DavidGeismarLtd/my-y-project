
module IdentifyUserPathSupport
  extend ActiveSupport::Concern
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
