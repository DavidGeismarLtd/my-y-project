# when using it, you should define a specific method `detect_locale`
module LocaleHandler
  extend ActiveSupport::Concern
  included do
    before_action(except: :switch_locale) do
      redirect_to_referer_with_default_locale unless url_locale
    end
    before_action(:set_locale, except: :switch_locale)
  end

  # all links created with link_to and url_for (on which link_to is based) are automatically expanded by the parameter
  def default_url_options
    { locale: I18n.locale }
  end

  protected

  def set_locale
    I18n.locale = current_locale
  end

  def current_locale
    url_locale ||
      extract_locale_from_accept_language_header ||
      current_tenant.default_locale ||
      I18n.default_locale
  end

  def url_locale
    params[:locale] if params[:locale]&.match(/#{accepted_locales.join('|')}/)
  end

  def redirect_to_referer_with_default_locale
    redirect_to url_with_selected_locale(
      request.url,
      current_tenant.default_locale
    ) and return
  end

  def extract_locale_from_accept_language_header
    http_accept_language = request.env['HTTP_ACCEPT_LANGUAGE'].scan(/^[a-z]{2}/).first
    http_accept_language if current_tenant.available_languages.include? http_accept_language
  end

  def accepted_locales
    @accepted_locales ||= current_tenant.available_languages_codes
  end
end
