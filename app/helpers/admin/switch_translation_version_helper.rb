module Admin
  module SwitchTranslationVersionHelper
    def admin_switch_translation_version_path
      return request.original_fullpath unless params[:after_action_redirect]

      uri =  URI.parse(request.original_fullpath)
      new_query_ar = URI.decode_www_form(String(uri.query)) << ['after_action_redirect', params[:after_action_redirect]]
      uri.query = URI.encode_www_form(new_query_ar)
      uri.to_s
    end
  end
end
