# when using it, you should define a specific method `detect_locale`
module LocaleHandler
  extend ActiveSupport::Concern
  # included do
  #   around_action :set_locale
  # end

  protected

  # def set_locale(&action)
  #   I18n.with_locale(
  #     current_locale,
  #     &action
  #   )
  # end

  def current_locale
    session[:locale] || extract_locale_from_accept_language_header
  end

  def extract_locale_from_accept_language_header
    accept_language = request.env['HTTP_ACCEPT_LANGUAGE']
    return unless accept_language

    accept_language = accept_language.scan(/^[a-z]{2}/).first
    return accept_language if %w[fr en].include?(accept_language)

    'fr'
  end
end
