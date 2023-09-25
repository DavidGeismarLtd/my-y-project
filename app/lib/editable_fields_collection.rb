class EditableFieldsCollection
  attr_reader :collection

  def initialize(editables_config)
    @collection = to_hash(editables_config)
  end

  def [](key)
    collection.fetch(key)
  rescue KeyError
    collection.fetch(:editable_field).fetch(:value).fetch(key)
  end

  private

  def to_hash(editables_config)
    editables_config.each_with_object({}) do |(param, editables), config|
      config[editables&.first&.class&.to_s&.underscore&.to_sym] ||= {}
      editables.each do |editable|
        config[editable.class.to_s.underscore.to_sym][param] ||= {}
        config[editable.class.to_s.underscore.to_sym][param][editable.label] = ::DataEditable.new(editable, param)
      end
    end
  end
end
