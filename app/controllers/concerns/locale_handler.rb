# when using it, you should define a specific method `detect_locale`
module LocaleHandler
  extend ActiveSupport::Concern

  included do
    before_action :set_locale, except: %i[switch_locale switch_currency]
  end

  # all links created with link_to and url_for (on which link_to is based) are automatically expanded by the parameter
  def default_url_options
    return {} if within_maglev_engine? && !maglev_preview?

    { locale: is_multilingual_account? ? I18n.locale : nil }
  end

  protected

  def set_locale
    # don't set the locale for the Maglev API/Editor routes

    return if within_maglev_engine? && !maglev_preview?
    if !maglev_preview? && !url_locale && request.get? && is_multilingual_account?
      return redirect_to_referer_with_default_locale
    end

    if maglev_site_enabled?
      Maglev::I18n.available_locales = maglev_site.locale_prefixes
      I18n.locale = Maglev::I18n.current_locale = current_locale
    else
      I18n.locale = current_locale
    end
  end

  def is_multilingual_account?
    return false unless current_tenant

    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, 'available_languages_count')
    current_tenant__available_languages_count = ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      current_tenant.available_languages.count
    end

    current_tenant__available_languages_count > 1
  end

  def current_locale
    url_locale || default_locale
  end

  def url_locale
    params[:locale] if params[:locale]&.match(/#{accepted_locales.join('|')}/)
  end

  def redirect_to_referer_with_default_locale
    binding.pry
    redirect_to url_with_selected_locale(
      request.url,
      default_locale
    )
  end

  def default_locale
    extract_locale_from_accept_language_header ||
      current_tenant.default_locale ||
      I18n.default_locale
  end

  def extract_locale_from_accept_language_header
    http_accept_language = request.env['HTTP_ACCEPT_LANGUAGE']&.scan(/^[a-z]{2}/)&.first
    http_accept_language if current_tenant.available_languages.pluck(:code).include? http_accept_language
  end

  def accepted_locales
    cache_key = ::Cache::Service.instance.build_cache_key(current_tenant.id, 'accepted_locales')
    @accepted_locales ||= ::Cache::Service.instance.fetch(cache_key, expires_in: 12.hours) do
      current_tenant.available_languages_codes
    end
  end
end
