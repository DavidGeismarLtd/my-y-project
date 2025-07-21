# frozen_string_literal: true

module Maglev::SizingHelper
  # Returns CSS classes for section spacing based on size
  def maglev_section_spacing(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'py-8'
    when 'large'
      'py-20'
    else # medium (default)
      'py-12'
    end
  end

  # Returns CSS classes for title styling based on size
  def maglev_title_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'text-2xl font-bold leading-8'
    when 'large'
      'text-5xl font-bold leading-[60px]'
    else # medium (default)
      'text-[40px] font-bold leading-[72px]'
    end
  end

  # Returns CSS classes for subtitle styling based on size
  def maglev_subtitle_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'text-base font-normal leading-6 mb-2'
    when 'large'
      'text-2xl font-normal leading-8 mb-6'
    else # medium (default)
      'text-[20px] font-normal leading-[28px] mb-4'
    end
  end

  # Returns CSS classes for text/description styling based on size
  def maglev_text_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'text-sm font-normal leading-6 mt-4'
    when 'large'
      'text-xl font-normal leading-8 mt-12'
    else # medium (default)
      'text-[20px] font-normal leading-8 mt-10'
    end
  end

  # Returns gap spacing between elements based on size
  def maglev_element_gap(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'gap-8'
    when 'large'
      'gap-20'
    else # medium (default)
      'gap-16'
    end
  end

  # Convenience method to get all sizing classes at once
  def maglev_sizing_classes(size = 'medium')
    {
      section_spacing: maglev_section_spacing(size),
      title_classes: maglev_title_classes(size),
      subtitle_classes: maglev_subtitle_classes(size),
      text_classes: maglev_text_classes(size),
      element_gap: maglev_element_gap(size)
    }
  end
end
