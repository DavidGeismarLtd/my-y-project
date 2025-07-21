module ApplicationHelper
  include VideoHelper

  def default_title
    current_tenant&.human_name || current_tenant&.name
  end

  def current_language
    @current_language ||= Language.find_by_code(I18n.locale)
  end

  def default_description
    'This website sells online trainings to help you improve your professional skills'
  end

  def current_currency
    @current_currency ||= Currency.find_by(code: session["tenant_#{current_tenant.id}_currency"]) || current_tenant.default_currency
  end

  def default_image
    if current_tenant.app_logo.attached?
      current_tenant.app_logo.url
    else
      'https://res.cloudinary.com/dockcyr0z/image/upload/v1637518913/yunoo_logo_dpogwy.png'
    end
  end

  def default_og_type
    'website'
  end

  def title(page_title)
    content_for(:title) { ActionController::Base.helpers.strip_tags(page_title.to_s) }
  end

  def description(page_description)
    content_for(:description) { ActionController::Base.helpers.strip_tags(page_description.to_s) }
  end

  def og_title(og_title)
    content_for(:og_title) { ActionController::Base.helpers.strip_tags(og_title.to_s) }
  end

  def og_description(og_description)
    content_for(:og_description) { ActionController::Base.helpers.strip_tags(og_description.to_s) }
  end

  def og_image(og_image)
    content_for(:og_image) { og_image.to_s }
  end

  def og_type(og_type)
    content_for(:og_type) { og_type.to_s }
  end

  def resource_name
    :user
  end

  def base_account?
    current_tenant.base_account?
  end

  def current_shop
    @shop
  end

  def app_config
    @app_config ||= current_tenant.global_config
  end

  def carousel_background_gradient_start
    current_tenant.app_style.background_gradient_start.present? ? current_tenant.app_style.background_gradient_start : '#0575E6'
  end

  def carousel_background_gradient_end
    current_tenant.app_style.background_gradient_end.present? ? "#{current_tenant.app_style.background_gradient_end}CC" : '#021b79CC'
  end

  def lms_test_account?
    current_tenant.subdomain == 'demo' &&
      current_tenant.domain == 'yunoo.io'
  end

  def current_tenant_and_lms_test_account?
    current_tenant && lms_test_account?
  end

  def resource
    @user ||= User.new
  end

  def stripe_public_key
    env_var = current_tenant.payment_mode_test? ? 'STRIPE_PLATFORM_TEST_PUBLIC_KEY' : 'STRIPE_PLATFORM_PUBLIC_KEY'
    ENV.fetch(env_var)
  end

  def devise_mapping
    @devise_mapping ||= Devise.mappings[:user]
  end

  def sign_up_path
    if current_tenant.b2c_only?
      main_app.new_user_registration_path
    elsif current_tenant.b2b_only?
      main_app.new_organization_path
    else
      main_app.select_account_path
    end
  end

  def maglev_switch_locale_path(locale)
    return maglev_alt_link(locale.to_sym) || request.path if rendering_maglev_page?

    main_app.switch_locale_path(locale: locale.to_s, current_path: request.path)
  end

  # ViewComponent: syntaxic sugar
  # Be Careful ! can't be use in a component within a component
  def component(name, *args, **kwargs, &)
    instance = "#{name.to_s.camelize}Component".constantize.new(*args, **kwargs)
    render(instance, &)
  end
end
