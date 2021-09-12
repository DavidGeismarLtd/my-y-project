# when using it, you should define a specific method `detect_locale`
module LocaleHandler
  extend ActiveSupport::Concern
  included do
    around_action :set_locale, unless: -> { base_app(request) }
  end

  protected

  def set_locale(&action)
    locale = if base_app(request)
               extract_locale_from_accept_language_header
             else
               current_shop&.locale || extract_locale_from_accept_language_header
             end
    I18n.with_locale(
      locale,
      &action
    )
  end

  def extract_locale_from_accept_language_header
    accept_language = request.env['HTTP_ACCEPT_LANGUAGE']
    return unless accept_language

    accept_language = accept_language.scan(/^[a-z]{2}/).first
    return accept_language if %w[fr en].include?(accept_language)

    'fr'
  end
end
