# == Schema Information
#
# Table name: registrations
#
#  id                             :bigint           not null, primary key
#  access_status                  :string
#  closed_at                      :datetime
#  granted_at                     :datetime
#  learning_item_type             :string
#  revoked_at                     :datetime
#  created_at                     :datetime
#  updated_at                     :datetime
#  account_id                     :bigint           not null
#  learning_item_id               :bigint
#  organization_credit_id         :bigint
#  organization_id                :bigint
#  payment_transaction_id         :bigint
#  product_id                     :bigint
#  stripe_revokation_event_id     :bigint
#  stripe_subscription_id         :string
#  training_budget_transaction_id :bigint
#  user_id                        :bigint           not null
#
# Indexes
#
#  index_registrations_on_account_id                      (account_id)
#  index_registrations_on_learning_item                   (learning_item_type,learning_item_id)
#  index_registrations_on_organization_credit_id          (organization_credit_id)
#  index_registrations_on_organization_id                 (organization_id)
#  index_registrations_on_payment_transaction_id          (payment_transaction_id)
#  index_registrations_on_product_id                      (product_id)
#  index_registrations_on_stripe_revokation_event_id      (stripe_revokation_event_id)
#  index_registrations_on_training_budget_transaction_id  (training_budget_transaction_id)
#  index_registrations_on_user_and_learning_item          (learning_item_type,learning_item_id,user_id) UNIQUE
#  index_registrations_on_user_id                         (user_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (stripe_revokation_event_id => stripe_events.id)
#  fk_rails_...  (user_id => users.id)
#
class Registration < ApplicationRecord
  include Learnable
  include Tenantable
  # associations
  belongs_to :user
  belongs_to :product, optional: true
  belongs_to :organization, optional: true
  belongs_to :payment_transaction, optional: true
  belongs_to :organization_credit, optional: true
  belongs_to :training_budget_transaction, optional: true

  belongs_to :stripe_revokation_event, foreign_key: :stripe_revokation_event_id, class_name: 'StripeEvent',
                                       optional: true
  # enums
  enum access_status: { granted: 'granted', revoked: 'revoked' }, _prefix: :access_status
  # validations
  validates :user_id, uniqueness: {
    scope: %i[learning_item_id learning_item_type access_status],
    conditions: -> { access_status_granted }
  }
  # scopes
  scope :with_subcriptions, -> { where.not(stripe_subscription_id: nil) }

  # TODO: store the result of this call in db for debug
  # {"status"=>"unable to invite user using this email"}
  def add_user_to_session_on_lms
    lms_client.add_user_to_session(
      session.lms_id,
      ERB::Util.url_encode(user.lms_email)
    )
  end

  def get_user_stats
    case account.lms_type
    when 'three_sixty_learning'
      lms_client.get_user_program_session_stats(
        session.lms_id,
        ERB::Util.url_encode(user.lms_email)
      )
    when 'moodle'
      {}
    end
  end

  def add_user_to_group_on_lms
    lms_client.add_user_to_group(
      group.lms_id,
      ERB::Util.url_encode(user.lms_email)
    )
  end

  def add_user_to_path_session_on_lms
    lms_client.add_users_to_path_session(
      path_session.lms_id,
      [user.lms_email]
    )
  end

  def add_user_to_moodle_course
    lms_client.enrolments.create(
      user_id: user.lms_id,
      course_id: learning_item.lms_id
    )
  end

  def add_user_to_rise_up_training
    lms_client.create_training_subscription(
      user.lms_id,
      learning_item.lms_id,
      {
        sendemail: true
      }
    )
  end

  def add_user_to_rise_up_training_path
    lms_client.create_training_path_subscription(
      user.lms_id,
      learning_item.lms_id
    )
  end

  def add_user_to_rise_up_session_group
    lms_client.create_session_group_subscription(
      user.lms_id,
      learning_item.lms_id
    )
  end

  def add_user_to_rise_up_group
    lms_client.register_users_to_group(
      learning_item.lms_id,
      [{
        id: user.lms_id
      }]
    )
  end

  def revoke_access!
    remove_from_learning_item
    update(
      access_status: 'revoked',
      revoked_at: Time.now
    )
  end

  def add_user_to_learning_item_on_lms
    case learning_item_type
    when 'ThreeSixtyLearning::Group'
      add_user_to_group_on_lms
    when 'ThreeSixtyLearning::Session'
      add_user_to_session_on_lms
    when 'ThreeSixtyLearning::PathSession'
      add_user_to_path_session_on_lms
    when 'Moodle::Course'
      add_user_to_moodle_course
    when 'RiseUp::Training'
      add_user_to_rise_up_training
    when 'RiseUp::Group'
      add_user_to_rise_up_group
    when 'RiseUp::SessionGroup'
      add_user_to_rise_up_session_group
    when 'RiseUp::TrainingPath'
      add_user_to_rise_up_training_path
    end
  end

  def remove_from_learning_item
    case learning_item_type
    when 'ThreeSixtyLearning::Group'
      remove_user_from_group
    when 'ThreeSixtyLearning::Session'
      remove_user_from_session
    when 'RiseUp::Training'
      remove_user_from_rise_up_training
    when 'RiseUp::Group'
      remove_user_from_rise_up_group
    when 'RiseUp::SessionGroup'
      remove_user_from_rise_up_session_group
    end
  end

  def remove_user_from_rise_up_session_group
    raise 'Not implemented'
  end

  def remove_user_from_rise_up_group
    raise 'Not implemented'
  end

  def remove_user_from_rise_up_training
    raise 'Not implemented'
  end

  def remove_user_from_group
    lms_client.remove_user_from_group(
      group._id,
      ERB::Util.url_encode(user.email)
    )
  end

  def is_for_a_fully_booked_learning_item?
    learning_item.is_a?(::ThreeSixtyLearning::Session) && session.fully_booked_on_lms?
  end

  def remove_user_from_session
    lms_client.remove_user_from_session(
      session._id,
      ERB::Util.url_encode(user.email)
    )
  end

  private

  def lms_client
    user.account.lms_client
  end
end
