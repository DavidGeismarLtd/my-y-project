module RedirectHelper
  def url_with_selected_locale(url, locale)
    path = URI(url).path
    binding.pry
    path_infos = Rails.application.routes.recognize_path(path)
    url_for(path_infos.merge(url_locale: locale))
  rescue ActionController::UrlGenerationError
    root_path(url_locale: locale)
  end
end
