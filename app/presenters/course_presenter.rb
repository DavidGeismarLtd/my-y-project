# TODO: CHECK PATTERN DECORATOR VS PRESENTER in RAILS and in GENERAL
class CoursePresenter
  include ActionView::Helpers::DateHelper
  def initialize(course:)
    @course = course
  end

  def wrapper_classes
    "#{base_classes} #{extra_classes}"
  end

  def title_and_duration
    return @course.yunoo_title unless duration?

    "#{@course.yunoo_title} (#{total_duration})"
  end

  def duration?
    @course.duration_in_hours > 0 || @course.duration_in_minutes > 0
  end

  def total_duration
    distance_of_time_in_words(@course.duration_in_hours.hours + @course.duration_in_minutes.minutes)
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
      action: 'click->expand#expand toggle_all@window->expand#toggle'
    }
  end
end
