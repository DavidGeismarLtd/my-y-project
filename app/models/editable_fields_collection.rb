class EditableFieldsCollection
  attr_accessor :collection
  def initialize(collection)
    @collection = collection
  end

  def value(label)
    value = collection.find { |field| field.label == label }&.value
    return label if value.blank?
    value
  end

  def id(label)
    collection.find { |field| field.label == label }&.id
  end

  def image_url(label)
    collection.find { |field| field.label == label }&.image&.attachment&.service_url
  end

  def texts
    collection.select { |field| field.is_text? }
  end

  def images
    collection.select { |field| field.image? }
  end
end
