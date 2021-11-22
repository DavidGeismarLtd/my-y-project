class ApplicationRecord < ActiveRecord::Base
  include TranslatableSupport
  self.abstract_class = true
end
