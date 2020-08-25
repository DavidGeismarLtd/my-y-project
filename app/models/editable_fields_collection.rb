class EditableFieldsCollection
  attr_accessor :collection
  def initialize(collection)
    @collection = to_hash(collection)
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
