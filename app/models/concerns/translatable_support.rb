module TranslatableSupport
  extend ActiveSupport::Concern

  included do
    extend Mobility
    include MonkeyPatchMobility
  end

  class_methods do
    MOBILITY_CLASSES = {
      string: MobilityStringTranslation,
      text: MobilityTextTranslation
    }
    def has_translatable_attribute?(attribute)
      translation_infos.map { |tr_config| tr_config[:key] }.include?(attribute.to_sym)
    end

    def translatable_attribute_type(attribute)
      config = translation_infos.find { |tr_config| tr_config[:key] == attribute.to_sym }
      config[:type]
    end

    def mobility_class_for(attribute_name)
      attr_type = translatable_attribute_type(attribute_name.to_sym)
      MOBILITY_CLASSES[attr_type]
    end
  end

  # def with_translations
  #   self.class.translatable_attributes.each do |attribute|
  #   end
  # end
end
