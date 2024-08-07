module LearningItemSupport
  extend ActiveSupport::Concern
  included do
    include LmsObjectSupport
    include LmsImageableSupport
    include AuthorableSupport
    include LmsObjectContentSupport
  end
end
