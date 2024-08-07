module AuthorableSupport
  extend ActiveSupport::Concern
  included do
    has_many :authors_authorables, as: :authorable, dependent: :destroy, class_name: 'AuthorsAuthorable'
    has_many :authors, through: :authors_authorables, source: :author
  end
end
