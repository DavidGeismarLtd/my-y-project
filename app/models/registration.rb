class Registration < ApplicationRecord
  belongs_to :user
  belongs_to :program

  validates :user, :program, presence: true

  def create_with_360(*args)
    create(args)
  end
end
