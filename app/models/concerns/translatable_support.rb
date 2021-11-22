module TranslatableSupport
  extend ActiveSupport::Concern
  class_methods do
    def translatable_attributes
      {}
    end
  end
end
