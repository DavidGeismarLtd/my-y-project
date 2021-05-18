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
      registrations.add_user_to_group
    end
  end

  def program_presenter
    program&.title
  end

  def mark_as_closed!
    update(closed_at: Time.current)
  end

  # TODO: store the result of this call in db for debug
  # {"status"=>"unable to invite user using this email"}
  def add_user_to_session
    lms_client.add_user_to_session(
      session._id,
      ERB::Util.url_encode(user.email)
    )
  end

  def add_user_to_group
    group_item = GroupItem.find_by(
      item_type: 'session',
      item_id: session.id
    ) || GroupItem.find_by(
      item_type: 'program',
      item_id: session.program.id
    )

    return unless group_item

    lms_client.add_user_to_group(
      group_item.group._id,
      ERB::Util.url_encode(user.email)
    )
  end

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
