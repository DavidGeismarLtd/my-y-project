class AdministrateFieldToClassService
  ALIASES = {

  }
  def self.call(field)
    field.name.singularize.to_sym
  end
end
