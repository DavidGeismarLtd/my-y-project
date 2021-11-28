module TranslatableSupport
  extend ActiveSupport::Concern
  class_methods do
    def translatable_attributes
      {}
    end

    def has_translatable_attribute(attribute)
      translatable_attributes.try(:[], attribute.name.to_sym)
    end
  end

  # def with_translations
  #   self.class.translatable_attributes.each do |attribute|
  #   end
  # end
end
