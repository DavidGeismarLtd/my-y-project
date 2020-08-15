module CategoryHelper
  def format(name)
    return name.upcase if name == 'dpc'
    name.capitalize
  end
end
