module CategoryHelper
  def format_category_name(name)
    return name.upcase if name == 'dpc'

    name.capitalize
  end
end
