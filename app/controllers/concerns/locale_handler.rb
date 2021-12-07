# when using it, you should define a specific method `detect_locale`
module LocaleHandler
  extend ActiveSupport::Concern
  included do
    before_action(except: :switch_locale) do
      redirect_to_referer_with_default_locale unless url_locale
    end
    around_action(:set_locale, except: :switch_locale)
  end

  protected

  def set_locale(&action)
    I18n.with_locale(
      current_locale,
      &action
    )
  end

  def current_locale
    url_locale || current_tenant.default_locale
  end

  def url_locale
    params[:url_locale] if params[:url_locale]&.match(/#{accepted_locales.join('|')}/)
  end

  def redirect_to_referer_with_default_locale
    redirect_to url_with_selected_locale(
      request.url,
      current_tenant.default_locale
    ) and return
  end

  def accepted_locales
    @accepted_locales ||= current_tenant.available_languages_codes
  end
end
