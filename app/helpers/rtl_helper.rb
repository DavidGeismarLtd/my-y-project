module RtlHelper
  def current_language_rtl?
    current_language&.rtl? || false
  end

  def text_direction
    current_language_rtl? ? 'rtl' : 'ltr'
  end

  def html_dir_attribute
    { dir: text_direction }
  end



  def direction_aware_class(ltr_class, rtl_class)
    current_language_rtl? ? rtl_class : ltr_class
  end

  def direction_aware_margin_class(base_class)
    return base_class unless current_language_rtl?

    # Convert left/right margin classes for RTL
    case base_class
    when /^ml-(\d+)$/ then "mr-#{$1}"
    when /^mr-(\d+)$/ then "ml-#{$1}"
    when /^-ml-(\d+)$/ then "-mr-#{$1}"
    when /^-mr-(\d+)$/ then "-ml-#{$1}"
    else base_class
    end
  end

  def direction_aware_padding_class(base_class)
    return base_class unless current_language_rtl?

    # Convert left/right padding classes for RTL
    case base_class
    when /^pl-(\d+)$/ then "pr-#{$1}"
    when /^pr-(\d+)$/ then "pl-#{$1}"
    else base_class
    end
  end

  def direction_aware_position_class(base_class)
    return base_class unless current_language_rtl?

    # Convert left/right positioning classes for RTL
    case base_class
    when /^left-(\d+)$/ then "right-#{$1}"
    when /^right-(\d+)$/ then "left-#{$1}"
    when 'left-0' then 'right-0'
    when 'right-0' then 'left-0'
    else base_class
    end
  end
end
