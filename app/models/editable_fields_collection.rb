class EditableFieldsCollection
  attr_accessor :collection
  def initialize(collection)
    @collection = to_hash(collection)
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

  private

  def to_hash(editable_fields)
    hash = {}
    editable_fields.each do |field|
      hash[field.label] = ::DataEditable.new(field)
    end
    return hash
  end
end
