class DeviseUsers::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  # See https://github.com/omniauth/omniauth/wiki/FAQ#rails-session-is-clobbered-after-callback-on-developer-strategy
  skip_before_action :verify_authenticity_token, only: :facebook
  skip_before_action :set_locale

  def facebook
    # You need to implement the method below in your model (e.g. app/models/user.rb)
    @user = User.from_omniauth(request.env['omniauth.auth'])
    Rails.logger.info 'User from omniauth'
    Rails.logger.info 'User inspect'
    Rails.logger.debug @user.inspect
    Rails.logger.info 'User valid?'
    Rails.logger.debug @user.valid?
    Rails.logger.info 'User errors?'
    Rails.logger.debug @user.errors

    if @user.persisted?
      sign_in_and_redirect @user, event: :authentication # this will throw if @user is not activated
      set_flash_message(:notice, :success, kind: 'Facebook') if is_navigational_format?
    else
      # NOTE: Removing extra as it can overflow some session stores
      session['devise.facebook_data'] = request.env['omniauth.auth'].except(:extra)
      redirect_to new_user_registration_url
    end
  end

  def google_oauth2
    # You need to implement the method below in your model (e.g. app/models/user.rb)
    logger.info "from_omniauth email: #{request.env['omniauth.auth'].info.email} provider: #{request.env['omniauth.auth'].provider} uid: #{request.env['omniauth.auth'].uid}"
    @user = User.from_omniauth(request.env['omniauth.auth'])
    Rails.logger.debug @user.inspect
    if @user.persisted?
      logger 'in redirection'
      sign_in_and_redirect @user, event: :authentication # this will throw if @user is not activated
      set_flash_message(:notice, :success, kind: 'Google') if is_navigational_format?
    elsif @user.errors.present?
      flash[:error] = @user.errors.full_messages.join(', ')
      redirect_to new_user_registration_url
    else
      session['devise.google_oauth2_data'] = request.env['omniauth.auth'].except('extra')
      redirect_to new_user_registration_url
    end
  end

  def failure
    redirect_to root_path
  end
end
