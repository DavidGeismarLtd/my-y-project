module RedirectHelper
  def referrer_url_with_selected_locale(locale)
    referrer_path = URI(request.referer).path
    referrer_path_infos = Rails.application.routes.recognize_path(referrer_path)
    url_for(referrer_path_infos.merge(url_locale: locale))
  rescue ActionController::UrlGenerationError
    root_path(url_locale: locale)
  end
end
