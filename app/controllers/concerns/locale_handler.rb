# when using it, you should define a specific method `detect_locale`
module LocaleHandler
  extend ActiveSupport::Concern
  included do
    around_action :set_locale
  end

  protected

  def set_locale(&action)
    I18n.with_locale(
      current_locale,
      &action
    )
  end

  def current_locale
    selected_language || default_language
  end

  def default_language
    current_tenant.shops.first.locale
  end

  def selected_language
    session.try(:[], current_tenant.name).try(:[], 'selected_language')
  end
end
