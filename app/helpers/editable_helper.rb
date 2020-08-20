module EditableHelper

  def data_editable_id(id)
    "data-editableid= #{@editable_fields.id('hero_background_image')}" if current_admin
  end

  def editable_class
    'editable' if current_admin
  end

  def editable_image_class
    'editable-image' if current_admin
  end
end
