# rename to learning managementsystems redirectscontroller
class SingleSignOnController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  skip_before_action :set_locale, raise: false

  RISE_UP_YUNOO_ROLE_MAPPING = {
    'ROLE_ADMIN' => 'manager',
    'ROLE_LEARNER' => 'customer'
  }.freeze

  def sign_in_yunoo
    token  = params[:jwttoken] || params[:token]
    secret = ENV.fetch('YUNOO_SSO_SECRET', nil)
  
    return render plain: 'Missing SSO secret', status: :internal_server_error if secret.blank?
  
    begin
      user_info = decode_token(token, secret)
      user      = find_user(user_info)

      Rails.logger.info("User info from Riseup SSO: #{user_info}")
  
      if user
        Rails.logger.info("User found Riseup SSO: #{user.email} (#{user.id})")
        # Update any missing fields from the token if they're available
        user.lms_id   = user_info['iduser']       if user.lms_id.blank? && user_info['id'].present?
        user.email    = user_info['email']    if user.email.blank? && user_info['email'].present?
        user.username = user_info['username'] if user.username.blank? && user_info['username'].present?
        user.save(validate: false) if user.changed?
        sign_in(user)
      elsif user_info['role'].present?
        Rails.logger.info("User not found in Riseup SSO: #{user_info['email'] || user_info['username']}")
        # print user_info
        Rails.logger.info("User not found in Riseup SSO: #{user_info}")
        user = build_user_from_token(user_info)
        user.save(validate: false)
        # check if user was saved by logging
        Rails.logger.info("User persisted ? #{user.persisted?}")
        Rails.logger.info("User errors ? #{user.errors.full_messages}")
        sign_in(user)
      else
        return render plain: 'Missing role in token', status: :unauthorized
      end
  
      redirect_to determine_route(user_info)
    rescue JWT::DecodeError
      render plain: 'Invalid token', status: :unauthorized
    rescue JWT::ExpiredSignature
      render plain: 'Token has expired', status: :unauthorized
    end
  end

  def create
    return redirect_to(lms_base_url, allow_other_host: true) if !current_user.lms_email || !current_tenant.sso_active?

    redirect_to(lms_learning_item_url, allow_other_host: true)
  end
  
  private
  
  # Decodes the JWT token using the provided secret and returns the payload as a Hash.
  def decode_token(token, secret)
    decoded = JWT.decode(token, secret, true, algorithm: 'HS256')
    decoded[0].with_indifferent_access
  end
  
  # Tries to find a user based on email if present, otherwise by username.
  def find_user(user_info)
    # Only query by lms_id if the provided iduser is present (not nil/empty)
    if user_info['iduser'].present?
      user = User.find_by(lms_id: user_info['iduser'])
      if user
        Rails.logger.info("User found in Riseup SSO by lms_id: #{user_info['iduser']}")
        return user
      end
    end
  
    # Continue to search by email if no user was found by lms_id
    if user_info['email'].present?
      user = User.find_by(email: user_info['email'])
      if user
        Rails.logger.info("User found in Riseup SSO by email: #{user_info['email']}")
        return user
      end
    end
  
    # Finally, search by username if no user was found by email
    if user_info['username'].present?
      user = User.find_by(username: user_info['username'])
      if user
        Rails.logger.info("User found in Riseup SSO by username: #{user_info['username']}")
        return user
      end
    end
    # Return nil if no user is found
    nil
  end
  
  # Builds a new user (Manager or Customer) from the token data.
  def build_user_from_token(user_info)
    role = yunoo_role(user_info['role'])
    common_attrs = {
      password: SecureRandom.hex(8),
      email: user_info['email'].presence,  # may be blank for JWT users
      first_name: user_info['firstname'],
      last_name: user_info['lastname'],
      account: current_tenant,
      username: user_info['username'],
      provider: 'rise_up',
      lms_id: user_info['iduser']
    }

    Rails.logger.info("Creating user from token: #{common_attrs}")
    Rails.logger.info("User role: #{role}")

    case role
    when 'manager'
      Manager.new(common_attrs)
    when 'customer'
      Customer.new(common_attrs)
    end
  end
  
  # Determines the redirection route based on token info or a default route.
  def determine_route(user_info)
    route = params[:route] || default_redirect_route_after_sso(yunoo_role(user_info['role']))
    route
  end

  def default_redirect_route_after_sso(yunoo_role)
    case yunoo_role
    when 'manager'
      admin_root_path
    when 'customer'
      root_path
    else
      root_path
    end
  end

  def yunoo_role(riseup_role)
    RISE_UP_YUNOO_ROLE_MAPPING[riseup_role]
  end

  def lms_base_url
    case current_tenant.lms_type
    when 'moodle'
      current_tenant.moodle_lms_base_url
    when 'three_sixty_learning'
      current_tenant.three_sixty_learning_base_url
    when 'rise_up'
      current_tenant.rise_up_base_url
    when 'yunoo'
      yunoo_paths_path
    # ADD NEW LMS HERE
    when 'canvas_instructure'
      current_tenant.canvas_instructure_base_url
    end
  end

  def lms_learning_item_url
    Rails.logger.info("Building LMS learning item URL for user: #{current_user.id} and learning_item_global_id: #{params[:lms_learning_item_global_id]}")
    return lms_base_url unless params[:lms_learning_item_global_id].present?
    
    SingleSignOn::BuildRedirectUrlService.call(
      user: current_user,
      learning_item_global_id: params[:lms_learning_item_global_id]
    )
  end
end
