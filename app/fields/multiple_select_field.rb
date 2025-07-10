# frozen_string_literal: true

require 'administrate/field/base'

class MultipleSelectField < Administrate::Field::Select
  def to_s
    data
  end

  def options_for_select
    resource.all
  end

  def resource
    attribute.to_s.gsub('ids', '').classify.constantize
  end

  def self.permitted_attribute(attribute, _options = {})
    { attribute.to_sym => [] }
  end

  def permitted_attribute
    self.class.permitted_attribute(attribute)
  end
end
