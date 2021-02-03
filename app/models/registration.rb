class Registration < ApplicationRecord
  belongs_to :user
  belongs_to :session
  delegate :program, to: :session

  validates :user, presence: true
  scope :open, -> { where(closed_at: nil) }
  scope :closed, -> { where.not(closed_at: nil) }
  scope :ended, -> { joins(:session).where('(sessions.lms_data::jsonb->> ?) < ?', 'endDate', Time.current) }

  def start_date
    session&.startDate
  end

  def end_date
    session&.endDate
  end

  def self.create_with_360(args)
    create(args).tap do |registration|
      registration.add_user_to_group
      registration.add_user_to_session
    end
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
