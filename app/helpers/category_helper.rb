module CategoryHelper
  def format_category_name(name)
    return name.upcase if name == 'dpc'

    name.capitalize
  end

  def description_text_truncated(description_raw)
    doc = Nokogiri::HTML(description_raw)
    doc.text.truncate(170)
  end
end
