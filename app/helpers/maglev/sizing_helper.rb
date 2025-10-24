# frozen_string_literal: true

module Maglev::SizingHelper
  # Returns CSS classes for section spacing based on size
  def maglev_section_spacing(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'py-8'
    when 'large'
      'py-20'
    when 'extra_large'
      'py-20'
    else # medium (default)
      'py-20'
    end
  end

  # Returns CSS classes for title styling based on size
  def maglev_title_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'text-lg font-bold leading-[normal] mb-[4px]'
    when 'large'
      'text-[32px] font-bold leading-[normal] mb-[12px]'
    when 'extra_large'
      'text-[40px] font-bold leading-[normal] mb-[12px]'
    else # medium (default)
      'text-2xl font-bold leading-[normal] mb-[8px]'
    end
  end

  # Returns CSS classes for subtitle styling based on size
  def maglev_subtitle_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'text-sm font-semibold leading-[normal] mb-[12px]'
    when 'large'
      'text-xl font-semibold leading-[normal] mb-[16px]'
    when 'extra_large'
      'text-2xl font-semibold leading-[normal] mb-[16px]'
    else # medium (default)
      'text-base font-semibold leading-[normal] mb-[16px]'
    end
  end

  # Returns CSS classes for text/description styling based on size
  def maglev_text_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'text-xs font-normal leading-[normal]'
    when 'large'
      'text-base font-normal leading-[normal]'
    when 'extra_large'
      'text-xl font-normal leading-[normal]'
    else # medium (default)
      'text-base font-normal leading-[normal]'
    end
  end

  # Returns CSS classes for button styling based on size
  def maglev_button_classes(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'btn-wrapper btn-sm mt-[16px] flex space-x-[12px]'
    when 'large'
      'btn-wrapper btn-lg mt-[24px] flex space-x-[16px]'
    when 'extra_large'
      'btn-wrapper btn-xl mt-[24px] flex space-x-[24px]'
    else # medium (default)
      'btn-wrapper btn-md mt-[24px] flex space-x-[16px]'
    end
  end

  # Returns gap spacing between elements based on size
  def maglev_element_gap(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'gap-8'
    when 'large'
      'gap-20'
    when 'extra_large'
      'gap-20'
    else # medium (default)
      'gap-16'
    end
  end

  def maglev_section_max_width(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'max-w-4xl'
    when 'large'
      'max-w-[95rem]'
    else # medium (default)
      'max-w-7xl'
    end
  end

  def maglev_section_padding(size = 'medium')
    case size.to_s.downcase
    when 'small'
      'py-12'
    when 'large'
      'py-24'
    else # medium (default)
      'py-20'
    end
  end

  # Convenience method to get all sizing classes at once
  def maglev_sizing_classes(size = 'medium')
    {
      section_spacing: maglev_section_spacing(size),
      title_classes: maglev_title_classes(size),
      subtitle_classes: maglev_subtitle_classes(size),
      text_classes: maglev_text_classes(size),
      button_classes: maglev_button_classes(size),
      element_gap: maglev_element_gap(size)
    }
  end
end
