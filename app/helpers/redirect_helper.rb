module RedirectHelper
  def url_with_selected_locale(path, locale)
    path_infos = Rails.application.routes.recognize_path(path)

    # NOTE: Only an early implementation
    if path_infos[:controller] == 'products' && path_infos[:action] == 'show'
      product = I18n.with_locale(path_infos[:locale]) do
        # TODO: We only need to load the slug here, don't need the full model
        Product.friendly.find(path_infos[:id])
      end

      I18n.with_locale(locale) do
        path_infos.merge!(id: product.slug || product.id)
      end
    end

    path_infos.merge!(locale: locale) if locale
    path_infos.merge!(skill_ids: params[:skill_ids]) if params[:skill_ids]
    path_infos.merge!(language_ids: params[:language_ids]) if params[:language_ids]
    url_for(path_infos)
  rescue ActionController::UrlGenerationError
    root_path(locale: locale)
  end
end
