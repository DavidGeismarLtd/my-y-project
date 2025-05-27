class LearningItemElementPresenter
  include ActionView::Helpers::DateHelper
  def initialize(learning_item_element:)
    @learning_item_element = learning_item_element
  end

  def wrapper_classes
    "#{base_classes} #{extra_classes}"
  end

  def title_and_duration
    return @learning_item_element.yunoo_title unless duration?

    "#{@learning_item_element.yunoo_title} (#{total_duration})"
  end

  def duration?
    # nil.to_i returns 0
    @learning_item_element.duration_in_minutes.to_i > 0
  end

  def total_duration
    distance_of_time_in_words(@learning_item_element.duration_in_minutes.minutes)
  end

  def base_classes
    'light-bg-primary'
  end

  def extra_classes
    'cursor-pointer' if @learning_item_element.description.present?
  end

  def data_attributes
    description_attributes
  end

  def description_attributes
    return {} unless @learning_item_element.description.present?

    {
      controller: 'expand',
      expand_elements_to_expand_selector_value: ".description-for-learning_item_element-#{@learning_item_element.id}",
      expand_active_class_value: 'fa-rotate-90',
      action: 'click->expand#expand toggle_all@window->expand#toggle'
    }
  end
end
