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
      'bg-orange-500'
    end
  end
end
