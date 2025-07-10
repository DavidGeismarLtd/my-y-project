# frozen_string_literal: true

require 'administrate/field/base'

class TrixTranslatableField < Administrate::Field::Trix
  def to_a
    ActsAsTenant.current_tenant.languages.map do |language|
      resource.send("#{attribute}_#{language.code}")
    end
  end

  def self.permitted_attribute(attr, _options = nil)
    ActsAsTenant.current_tenant.available_languages_codes.map do |locale|
      "#{attr}_#{locale}".downcase.underscore
    end
  end
end
