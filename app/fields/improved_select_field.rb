# frozen_string_literal: true

require 'administrate/field/base'

class ImprovedSelectField < Administrate::Field::Select
  def to_s
    data
  end

  def to_a
    return unless attribute == :publication_status

    ActsAsTenant.current_tenant.languages.map do |language|
      resource.send("#{attribute}_#{language.code}")
    end
  end
end
