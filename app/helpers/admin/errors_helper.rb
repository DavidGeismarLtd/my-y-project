module Admin
  module ErrorsHelper
    def render_error_messages(object, attribute)
      return unless object.errors[attribute].any?

      content_tag :div, class: 'error-messages' do
        object.errors[attribute].join(', ')
      end
    end

    def error_klass(object, attribute)
      'field-unit--error' if object.errors[attribute.name.to_sym].any?
    end
  end
end
