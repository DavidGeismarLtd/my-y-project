module PresentSelectOptionsSupport
  extend ActiveSupport::Concern
  class_methods do
    def present_select_options(*select_fields)
      select_fields.each do |select_field|
        pluralized_select_field = select_field.to_s.pluralize
        define_singleton_method "present_#{pluralized_select_field}" do
          send(pluralized_select_field).map do |k, _v|
            Translator.new(k) do |k|
              I18n.t "activerecord.attributes.#{to_s.underscore}.#{pluralized_select_field}.#{k}"
            end
          end
        end
      end
    end
  end
end
