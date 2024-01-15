module TranslatableSupport
  extend ActiveSupport::Concern
  included do
    extend Mobility
  end

  class_methods do
    def translatable_attributes
      mobility_attributes + translatable_attachement_attributes
    end

    def translatable_attachement_attributes
      []
    end
  end
end
