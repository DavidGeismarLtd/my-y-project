module EditableHelper

  def data_editable_id(label)
    "data-editableid= #{@editable_fields.id(label)}" if current_admin
  end

  def editable_text_class
    'editable editable-text' if current_admin
  end

  def editable_image_class
    'editable-image' if current_admin
  end

  def editable_model_class
    'editable editable-model' if current_admin
  end

  def data_editable_model(model)
    "data-editablemodel= #{model}" if current_admin
  end

  def data_editable_route(route)
    "data-editableroute= #{route}" if current_admin
  end

  def data_editable_param(param)
    "data-editableparam= #{param}" if current_admin
  end


  def data_editables(data_editable)
    "data-editablemodel=#{data_editable.model} data-editableroute=#{data_editable.route} data-editableparam=#{data_editable.param}" if current_admin
  end
end
