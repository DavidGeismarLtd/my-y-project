module MonkeyPatchMobility
  extend ActiveSupport::Concern
  included do
    extend ClassMethods
    class << self
      alias_method :original_translates, :translates
      alias_method :translates, :translates_with_garbage
    end
  end

  module ClassMethods
    def translates_with_garbage(*keys, options)
      store_translation_infos(*keys, options)
      original_translates(*keys, options)
    end

    def translation_infos
      @translation_config || []
    end

    def store_translation_infos(*keys, options)
      keys.each do |key|
        (@translation_config ||= []).push({ key: key, type: options[:type] })
      end
    end
  end
end
