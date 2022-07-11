module LocalesValidationSupport
  extend ActiveSupport::Concern

  class_methods do
    def localy_validates(validations = {}, *keys)
      LocalesValidation.call(self, validations, *keys)
    end
  end
end
