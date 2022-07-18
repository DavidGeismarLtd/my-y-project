module LocalesValidationSupport
  extend ActiveSupport::Concern

  class_methods do
    def localy_validates(*keys, validations)
      LocalesValidation.call(self, *keys, validations)
    end
  end
end
