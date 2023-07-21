require 'administrate/field/base'

class PublicationStatusField < Administrate::Field::Base
  def self.permitted_attribute(_attr, _options = nil)
    { publication_status: {} }
  end
end
