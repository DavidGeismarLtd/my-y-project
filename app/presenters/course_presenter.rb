class CoursePresenter
  def initialize(course:)
    @course = course
  end

  def wrapper_classes
    "#{base_classes} #{extra_classes}"
  end

  def title_and_duration
    return @course.yunoo_title unless duration_defined?

    "#{@course.yunoo_title} (#{total_duration})"
  end

  def duration_defined?
    (@course.duration_in_hours.present? && @course.duration_in_hours > 0) || (@course.duration_in_minutes.present? && @course&.duration_in_minutes > 0)
  end

  def total_duration
    if @course.duration_in_hours > 0 && @course.duration_in_minutes > 0
      "#{@course.duration_in_hours} #{I18n.t('program_card.duration_unit.short_hours')} #{@course.duration_in_minutes} #{I18n.t('program_card.duration_unit.short_minutes')}"
    elsif @course.duration_in_hours > 0
      "#{@course.duration_in_hours} #{I18n.t('program_card.duration_unit.short_hours')}"
    elsif @course.duration_in_minutes > 0
      "#{@course.duration_in_minutes} #{I18n.t('program_card.duration_unit.short_minutes')}"
    end
  end

  def base_classes
    'light-bg-primary'
  end

  def extra_classes
    'cursor-pointer' if @course.description.present?
  end

  def preview_classes
    'open-modal cursor-pointer video-preview-modal-open video-preview-modal-open'
  end

  def preview_attributes
    return {} unless @course.preview_video_url.present?

    {
      preview_url: "#{@course.preview_video_url}?rel=1&enablejsapi=1 data-target-id=video-preview-modal"
    }
  end

  def data_attributes
    description_attributes.merge(
      preview_attributes
    )
  end

  def description_attributes
    return {} unless @course.description.present?

    {
      controller: 'expand',
      expand_elements_to_expand_selector_value: ".description-for-course-#{@course.id}",
      expand_active_class_value: 'fa-rotate-90',
      expand_active_elements_selector_value: ".show-description-caret-#{@course.id}",
      action: 'click->expand#expand toggle_all@window->expand#toggle'
    }
  end
end
