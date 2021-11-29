# frozen_string_literal: true

module Admin
  module TranslationHelper
    def admin_translation_path_params(resource, attribute, language)
      {
        after_action_redirect: request.original_fullpath,
        admin_translation_param_key(attribute) => admin_translation_params(attribute, language, resource)
      }
    end

    def admin_translation_param_key(attribute)
      resource_class
        .mobility_class_for(attribute)
        .to_s
        .underscore
        .to_sym
    end

    def admin_translation_params(attribute, language, resource)
      {
        key: attribute,
        locale: language,
        translatable: {
          value: resource.to_global_id.to_s
        }
      }
    end
  end
end
