class Registration < ApplicationRecord
  belongs_to :user
  belongs_to :program
  belongs_to :session

  validates :user, :program, presence: true
  validates :start_date, presence: true
  scope :open, -> { where(closed_at: nil) }
  scope :closed, -> { where.not(closed_at: nil) }
  scope :ended, -> { where('end_date < ?', Time.current) }

  def self.create_with_360(args)
    create(args).tap do |registration|
      registration.add_user_to_group
      registration.add_user_to_session
    end
  end

  def self.default_duration(program)
    program.category.name == 'dpc' ? 1.month : 1.year
  end

  def mark_as_closed!
    update(closed_at: Time.current)
  end

  def add_user_to_session
    LMS_CLIENT.add_user_to_session(
      session._id,
      user.email
    )
  end

  def add_user_to_group
    AddUserTo360LearningGroupService.call(
      program: program,
      user: user
    )
  end

  def remove_user_from_group
    RemoveUserFrom360LearningGroupService.call(
      program: program,
      user: user
    )
  end

  def remove_user_from_session
    RemoveUserFrom360LearningSessionService.call(
      program: program,
      user: user
    )
  end
end
