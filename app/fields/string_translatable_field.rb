# frozen_string_literal: true

require 'administrate/field/base'

class StringTranslatableField < Administrate::Field::String
  def to_s
    data
  end

  def to_a
    ActsAsTenant.current_tenant.languages.map do |language|
      resource.send("#{attribute}_#{language.code}")
    end
  end
end
