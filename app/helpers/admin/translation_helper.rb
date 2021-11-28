# frozen_string_literal: true

module Admin
  module TranslationHelper
    def translation_klass(resource_klass, attribute)
      "Mobility#{resource_klass.translatable_attributes[attribute.name.to_sym].to_s.classify}Translation".constantize
    end

    def translation_path(translation, translation_klass, params)
      send(
        translation_path_helper(
          translation_path_method(translation),
          translation_klass
        ),
        *[translation, params].compact
      )
    end

    def translation_config(translation, path)
      {
        method: translation_path_method(translation),
        path: path,
        value: translation&.value
      }
    end

    def translation_path_method(translation)
      translation ? 'edit' : 'new'
    end

    def translation_path_helper(prefix_method, translation_klass)
      "#{prefix_method}_admin_#{translation_klass.to_s.underscore}_path"
    end

    def translation_path_params(prefix_method, resource_klass, page, klass, attribute, available_language)
      {
        after_action_redirect: send("#{prefix_method}admin_#{resource_klass.to_s.underscore}_path", page.resource),
        klass.to_s.underscore.to_sym => {
          key: attribute.name,
          locale: available_language.code,
          translatable: {
            value: page.resource.to_global_id.to_s
          }
        }
      }
    end
  end
end
