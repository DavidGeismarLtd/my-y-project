module ApplicationHelper
  def default_title
    'Yunoo'
  end

  def default_description
    'Please add a description here to improve SEO'
  end

  def title(page_title)
    content_for(:title) { page_title.to_s }
  end

  def description(page_description)
    content_for(:description) { page_description.to_s }
  end

  def resource_name
    :user
  end

  def base_account?
    current_tenant.base_account?
  end

  def app_styles
    @app_styles ||= current_tenant&.app_style || default_app_styles
  end

  def current_shop
    @shop
  end

  def app_config
    @app_config ||= current_tenant.global_config
  end

  def default_app_styles; end

  def carousel_background_gradient_start
    app_styles.background_gradient_start.present? ? app_styles.background_gradient_start : '#0575E6'
  end

  def carousel_background_gradient_end
    app_styles.background_gradient_end.present? ? "#{app_styles.background_gradient_end}CC" : '#021b79CC'
  end

  def lms_test_account?
    current_tenant.subdomain == 'demo' &&
      current_tenant.domain == 'yunoo.io'
  end

  def resource
    @user ||= User.new
  end

  def stripe_public_key
    env_var = current_tenant.stripe_payment_mode_test? ? 'STRIPE_PLATFORM_TEST_PUBLIC_KEY' : 'STRIPE_PLATFORM_PUBLIC_KEY'
    ENV.fetch(env_var)
  end

  def devise_mapping
    @devise_mapping ||= Devise.mappings[:user]
  end
end
