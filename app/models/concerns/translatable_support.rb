module TranslatableSupport
  extend ActiveSupport::Concern
  included do
    extend Mobility
  end

  class_methods do
    def translatable_attributes
      if respond_to?(:mobility_attributes)
        mobility_attributes + translatable_attachement_attributes
      else
        translatable_attachement_attributes
      end
    end

    def translatable_attachement_attributes
      []
    end
  end
end
