# frozen_string_literal: true

# Author class
class Author < ApplicationRecord
  has_one_attached :avatar
  validates :first_name, :last_name, :bio, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

  def self.get_or_create(lms_program_author)
    author = Author.find_by_email(lms_program_author)
    return author if author

    author = Author.new(email: lms_program_author)
    author if author.save(validate: false)
  end
end
