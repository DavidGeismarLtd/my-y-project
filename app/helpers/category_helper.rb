module CategoryHelper
  def format_category_name(name)
    return name.upcase if name == 'dpc'
    name.capitalize
  end

  def category_name_to_icon(name)
    mapping = {
      'dpc' => 'recycle',
      'attestation universitaire' => 'bookmark',
      'masterclass' => 'star'
    }
    icon_name = mapping[name] || 'recycle'
    icon_name
  end
end
