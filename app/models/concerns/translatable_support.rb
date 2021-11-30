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

    def fallback_config
      config = {}
      available_locales_codes.each do |code|
        config[code.to_sym] = ActsAsTenant.current_tenant.default_locale.to_sym
      end
      config
    end

    def available_locales_codes
      ActsAsTenant.current_tenant&.available_langagues_codes || []
    end

    def has_translatable_attribute?(attribute)
      translation_infos.map { |tr_config| tr_config[:key] }.include?(attribute.to_sym)
    end

    def translatable_attribute_type(attribute)
      config = translation_infos.find { |tr_config| tr_config[:key] == attribute.to_sym }
      config[:type]
    end

    def mobility_class_for(attribute_name)
      attr_type = translatable_attribute_type(attribute_name.to_sym)
      klass = MOBILITY_CLASSES[attr_type]

      return klass if klass

      raise "Cannot match Translation class for  #{self} #{attribute_name}"
    end

    def string_translation_keys
      string_trs = translation_infos.select do |tr_config|
        tr_config[:type] == :string
      end
      string_trs.map { |string_tr| string_tr[:key] }
    end

    def text_translation_keys
      text_trs = translation_infos.select do |tr_config|
        tr_config[:type] == :text
      end
      text_trs.map { |text_tr| text_tr[:key] }
    end
  end

  def translations_for(attribute)
    @translations.select do |translation|
      translation.key == attribute
    end
  end

  def missing_translations_for(attribute)
    self.class.available_locales_codes - translations_for(attribute).map(&:locale)
  end

  def translations
    @translations || []
  end

  def present_for_translation(attribute, _locale)
    Mobility.with_locale ActsAsTenant.current_tenant.backoffice_language do
      <<-PRESENT_FOR_TRANSLATION
        #{I18n.t("activerecord.models.#{self.class.to_s.underscore}.one")}
        - #{I18n.t("activerecord.attributes.#{self.class.to_s.underscore}.#{attribute}")} :
        #{send(attribute)}"
      PRESENT_FOR_TRANSLATION
    end
  end

  def with_cached_translations
    @translations ||= MobilityTextTranslation.where(
      translatable: self,
      key: self.class.text_translation_keys.map(&:to_s),
      locale: self.class.available_locales_codes
    ) +
                      MobilityStringTranslation.where(
                        translatable: self,
                        key: self.class.string_translation_keys.map(&:to_s),
                        locale: self.class.available_locales_codes
                      )
    self
  end
end
