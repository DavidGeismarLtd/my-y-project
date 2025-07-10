module Lms
  module LearningItemSupport
    extend ActiveSupport::Concern
    included do
      include BaseObjectSupport
      include SlugSupport
      include ImageSupport
      include ::AuthorableSupport
    end

    def short_yunoo_title
      lms_name.truncate(69)
    end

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
end
