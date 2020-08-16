class EditableFieldsCollection
  attr_accessor :collection
  def initialize(collection)
    @collection = collection
  end

  def value(label)
    collection.find { |field| field.label == label }.value
  end

  def id(label)
    collection.find { |field| field.label == label }.id
  end

  def texts
    collection.select { |field| field.kind == 'text' }
  end

  def images
    collection.select { |field| field.kind == 'image' }
  end
end
