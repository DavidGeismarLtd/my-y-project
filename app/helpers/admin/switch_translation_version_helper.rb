module Admin
  module SwitchTranslationVersionHelper
    def change_after_action_redirect_with_locale(path, locale)
      if path
        uri = URI.parse(path)
        query = Rack::Utils.parse_query(uri.query)
        after_action_redirect = query['after_action_redirect']
        if after_action_redirect
          query['after_action_redirect'] = path_with_translation_locale(after_action_redirect, locale)
          uri.query = Rack::Utils.build_query(query)
          uri.to_s
        else
          path_with_translation_locale(path, locale)
        end
      end
    end

    def path_with_translation_locale(path, _locale)
      if path
        uri = URI.parse(path)
        query = Rack::Utils.parse_query(uri.query)
        query['translation_locale'] = params[:translation_locale] || current_tenant.default_locale
        uri.query = Rack::Utils.build_query(query)
        uri.to_s
      end
    end
  end
end
