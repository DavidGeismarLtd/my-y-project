class Registration < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :user
  belongs_to :session
  belongs_to :account
  delegate :program, to: :session, allow_nil: true
  validates :user, presence: true
  validates :session, presence: true

  def session_start_date
    session&.startDate
  end

  def session_end_date
    session&.endDate
  end

  def self.create_with_360(args)
    create(args).tap do |registration|
      registration.add_user_to_session
    end
  end

  def program_presenter
    program&.title
  end

  def mark_as_closed!
    update(closed_at: Time.current)
  end

  # to do store the result of this call in db for debug
  # {"status"=>"unable to invite user using this email"}
  def add_user_to_session
    lms_client.add_user_to_session(
      session._id,
      ERB::Util.url_encode(user.email)
    )
  end

  # def add_user_to_group
  #   AddUserTo360LearningGroupService.call(
  #     program: program,
  #     user: user
  #   )
  # end
  #
  # def remove_user_from_group
  #   RemoveUserFrom360LearningGroupService.call(
  #     program: program,
  #     user: user
  #   )
  # end

  def remove_user_from_session
    RemoveUserFrom360LearningSessionService.call(
      program: program,
      user: user
    )
  end

  private

  def lms_client
    user.account.lms_client
  end
end
