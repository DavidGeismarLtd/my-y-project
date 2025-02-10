module FlashHelper
  def flash_bg_color(flash_type)
    case flash_type
    when :success
      'bg-green-500'
    when :error
      'bg-red-500'
    when :notice
      'bg-blue-500'
    when :alert
      'bg-red-500'
    end
  end
  def flash_icon(flash_type)
    case flash_type
    when :success
      'fa-fw fa-solid fa-circle-check'
    when :error
      'fa-fw fa-solid fa-circle-exclamation'
    when :notice
      'fa-fw fa-solid fa-circle-info'
    when :alert
      'fa-fw fa-solid fa-triangle-exclamation'
    else
      'fa-fw fa-solid fa-circle-info'
    end
  end
end
