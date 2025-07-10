# when using it, you should define a specific method `detect_locale`
module AdminLocaleHandler
  extend ActiveSupport::Concern
  included do
    around_action :set_locale
  end

  protected

  def set_locale(&action)
    I18n.with_locale(
      current_admin_locale,
      &action
    )
  end

  def current_admin_locale
    current_tenant.global_config.backoffice_language
  end
end
