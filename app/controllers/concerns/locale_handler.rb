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
    url_locale || selected_language || current_tenant.default_locale
  end

  def url_locale
    return unless params[:url_locale].present?

    return params[:url_locale] if params[:url_locale]&.match(/#{accepted_locales.join('|')}/)

    redirect_to url_with_selected_locale(
      request.url,
      current_tenant.default_locale
    ) and return
  end

  def accepted_locales
    @accepted_locales ||= current_tenant.available_languages_codes
  end

  def selected_language
    session.try(:[], current_tenant.name).try(:[], 'selected_language')
  end
end
