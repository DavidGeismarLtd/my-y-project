module RedirectHelper
  def url_with_selected_locale(url, locale)
    path = URI(url).path
    path_infos = Rails.application.routes.recognize_path(path)

    # NOTE: Only an early implementation
    if path_infos[:controller] == 'programs' && path_infos[:action] == 'show'
      path_infos
        .merge!(
          id: translate_program_slug(
            program_id: path_infos[:id],
            from: path_infos[:locale],
            to: locale
          )
        )
    end

    path_infos.merge!(locale: locale) if locale
    path_infos.merge!(skill_ids: params[:skill_ids]) if params[:skill_ids]
    path_infos.merge!(language_ids: params[:language_ids]) if params[:language_ids]
    url_for(path_infos)
  rescue ActionController::UrlGenerationError
    root_path(locale: locale)
  end

  private

  def translate_program_slug(program_id:, from:, to:)
    program = I18n.with_locale(from) do
      # TODO: We only need to load the slug here, don't need the full model
      Program.friendly.find(program_id)
    end

    I18n.with_locale(to) do
      program.slug
    end
  end
end
