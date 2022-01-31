module Admin
  module SwitchTranslationVersionHelper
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
