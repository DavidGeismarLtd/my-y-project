class ApplicationRecord < ActiveRecord::Base
  include TranslatableSupport
  include PresentSelectOptionsSupport

  self.abstract_class = true
end
