module RtlHelper
  def current_language_rtl?
    current_language&.rtl? || false
  end

  def text_direction
    current_language_rtl? ? 'rtl' : 'ltr'
  end

  def html_dir_attribute
    "dir=\"#{text_direction}\"".html_safe
  end

  def direction_aware_class(ltr_class, rtl_class)
    current_language_rtl? ? rtl_class : ltr_class
  end

  def direction_aware_margin_class(css_class)
    return css_class unless current_language_rtl?

    # Convert left/right margin classes for RTL
    css_class.gsub(/\bml-/, 'TEMP_MR_')
             .gsub(/\bmr-/, 'ml-')
             .gsub(/\bTEMP_MR_/, 'mr-')
  end
end
