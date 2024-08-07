module LmsObjectContentSupport
  extend ActiveSupport::Concern

  def visible_elements
    []
  end

  def has_course_content?
    visible_elements.any?
  end

  def preload_course_content_associations
    {}
  end
end
