# frozen_string_literal: true

# Author class
class Author < ApplicationRecord
  has_one_attached :avatar
  validates :first_name, :last_name, :bio, presence: true

  def full_name
    "#{first_name} #{last_name}"
  end

  def self.find_by_email_or_create_no_validate(lms_program_author)
    author = find_or_initialize_by(email: lms_program_author)

    author.tap { author.save(validate: false) } if author.new_record?
  end
end
