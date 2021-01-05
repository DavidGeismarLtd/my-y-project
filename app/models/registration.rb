class Registration < ApplicationRecord
  DEFAULT_DURATION = 1.month.freeze

  belongs_to :user
  belongs_to :program

  validates :user, :program, presence: true
  validates :start_date, presence: true
  scope :open, -> { where(closed_at: nil) }
  scope :closed, -> { where.not(closed_at: nil) }
  scope :ended, -> { where('end_date < ?', Time.current) }

  def create_with_360(*args)
    create(args)
    add_user_to_group
  end

  def mark_as_closed!
    update(closed_at: Time.current)
  end

  private

  def add_user_to_group
    # TODO, get group id
    # TODO, Add user to group
    # AddUserTo360LearningGroupService.call(group_id, user.email)
  end
end
