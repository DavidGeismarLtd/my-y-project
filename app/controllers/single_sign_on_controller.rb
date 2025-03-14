# rename to learning managementsystems redirectscontroller
class SingleSignOnController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  skip_before_action :set_locale, raise: false

  RISE_UP_YUNOO_ROLE_MAPPING = {
    'ROLE_ADMIN' => 'manager',
    'ROLE_LEARNER' => 'customer'
  }.freeze

  def sign_in_yunoo
    token = params[:jwttoken] || params[:token]
    secret = ENV.fetch('YUNOO_SSO_SECRET', nil)
    if secret.blank?
      render plain: 'Missing SSO secret', status: :internal_server_error
      return
    end
    begin
      # Decode the JWT
      decoded_token = JWT.decode(token, secret, true, { algorithm: 'HS256' })
      user_info = decoded_token[0].with_indifferent_access

      jti = user_info['jti']

      # Check if the token has already been used (replay attack prevention)
      # if JwtTracker.exists?(jti:)
      #   render plain: 'Token has already been used', status: :unauthorized
      #   return
      # end
      # Find or create the user
      user = User.find_by(email: user_info['email'])

      if user
        sign_in(user)
      elsif user_info['role'].present?
        # log user role
        Rails.logger.info("User role: #{user_info['role']}")
        yunoo_role = yunoo_role(user_info['role'])

        user = case yunoo_role
               when 'manager'
                 Manager.new(password: SecureRandom.hex(8), email: user_info['email'], first_name: user_info['firstname'],
                             last_name: user_info['lastname'], account: current_tenant)
               when 'customer'
                # log user data
                Rails.logger.info("User data: #{user_info}")
                Rails.logger.info("User email: #{user_info['email']}")
                Rails.logger.info("User first name: #{user_info['firstname']}")
                Rails.logger.info("User last name: #{user_info['lastname']}")
                Rails.logger.info("Keys: #{user_info.keys.inspect}")
                 Customer.new(password: SecureRandom.hex(8), email: user_info['email'], first_name: user_info['firstname'],
                              last_name: user_info['lastname'], account: current_tenant)
               end
        user.save(validate: false)
        # log user 
        Rails.logger.info("User: #{user.attributes}")
        Rails.logger.info("logging in user")
        sign_in(user)
      else
        render plain: 'Missing role in token', status: :unauthorized
        return
      end
      # Store token usage (Prevent Replay Attack)
      # JwtTracker.create!(jti:, used_at: Time.current)
      route = params[:route] || default_redirect_route_after_sso(yunoo_role)
      # Redirect to the route provided, fallback if nil
      redirect_to route, notice: 'Successfully logged in!'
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
    SingleSignOn::BuildRedirectUrlService.call(
      user: current_user,
      learning_item_global_id: params[:lms_learning_item_global_id]
    )
  end
end
