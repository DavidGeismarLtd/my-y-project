class ApplicationRecord < ActiveRecord::Base
  include TranslatableSupport
  include PresentSelectOptionsSupport
  include CustomFieldSupport

  self.abstract_class = true
end
