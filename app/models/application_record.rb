class ApplicationRecord < ActiveRecord::Base
  include TranslatableSupport
  include LocalesValidationSupport
  self.abstract_class = true
end
