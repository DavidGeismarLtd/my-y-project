# rename to learning managementsystems redirectscontroller
class SingleSignOnController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  skip_before_action :set_locale, raise: false

  # http://riseup-fr-en-eur-gbp-maglev-with-stripe-enterprise.lvh.me:3000/yunoo-sso?token=eyJhbGciOiJIUzI1NiJ9.eyJlbWFpbCI6ImRhdmlkZ2Vpc21hckB5dW5vby5pbyIsImV4cCI6MTcyNzc3ODY5NCwianRpIjoiZTRiZjMwODEtMTBiZi00OGQ3LWExM2MtODBiZWRhYmUyZmFmIn0.qlnH5p0Ggl6xTGwJsPUaABhkplavxyBcG8gwaaUQAY8
  def sign_in_yunoo
    # Fetch the token from the Authorization header
    auth_header = request.headers['Authorization']

    # Check if the header is present and correctly formatted (starts with 'Bearer ')
    if auth_header.blank? || !auth_header.start_with?('Bearer ')
      render plain: 'Authorization header missing or malformed', status: :unauthorized
      return
    end

    # Extract the token by removing the 'Bearer ' part
    token = auth_header.split(' ').last
    route = params[:route] || admin_root_path # Default to root if no route is provided
    secret = ENV.fetch('YUNOO_SSO_SECRET', nil)

    begin
      # Decode the JWT
      decoded_token = JWT.decode(token, secret, true, { algorithm: 'HS256' })
      user_info = decoded_token[0]

      jti = user_info['jti']
      # Check if the token has already been used (replay attack prevention)
      if JwtTracker.exists?(jti:)
        render plain: 'Token has already been used', status: :unauthorized
        return
      end

      # Find or create the user
      user = User.find_or_create_by(email: user_info['email'])

      # Sign in the user (using Devise or any other authentication method)
      sign_in(user)

      JwtTracker.create!(jti:, used_at: Time.now)

      # Redirect to the route provided in the URL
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
