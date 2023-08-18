class DataEditable
  attr_accessor :route, :model, :param, :value, :instance

  # format :json should be dealt by the frontend api
  def initialize(field, param = :value)
    @route = "/#{field.class.to_s.underscore.pluralize}/#{field.id}"
    @model = field.class.to_s.underscore
    @param = param
    # bullet detects a n+1 query here
    # but I cannot see an extra query in the logs
    # so I am not sure if this is a false positive
    # or if it is a bug in bullet
    @value = field.send(param)
    @instance = field
  end
end
