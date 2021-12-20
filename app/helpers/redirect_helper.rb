module RedirectHelper
  def url_with_selected_locale(url, locale)
    path = URI(url).path
    path_infos = Rails.application.routes.recognize_path(path)
    path_infos.merge!(locale: locale) if locale
    path_infos.merge!(skill_ids: params[:skill_ids]) if params[:skill_ids]
    path_infos.merge!(language_ids: params[:language_ids]) if params[:language_ids]
    url_for(path_infos)
  rescue ActionController::UrlGenerationError
    root_path(url_locale: locale)
  end
end
