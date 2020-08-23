class DataEditable
  attr_accessor :route, :model, :param, :value
  #format :json should be dealt by the frontend api
  def initialize(field, param = :value)
    @route ="#{field.class.to_s.underscore.pluralize}/#{field.id}"
    @model = field.class.to_s.underscore
    @param = param
    @value = field.send(param)
  end


  # to do move to helper access to current_admin
  def data_editables
    "data-editablemodel=#{model} data-editableroute=#{route} data-editableparam=#{param}"
  end
end
