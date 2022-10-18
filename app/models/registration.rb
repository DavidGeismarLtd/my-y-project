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
# TODO question for Ben
# should registration belongs_to organization_user
# or is it ok to have belongs_to user
# + belongs to organization
class Registration < ApplicationRecord
  include Learnable
  acts_as_tenant(:account)
  belongs_to :user
  belongs_to :account
  belongs_to :product, optional: true
  belongs_to :organization, optional: true
  belongs_to :payment_transaction, optional: true
  belongs_to :organization_credit, optional: true
  belongs_to :training_budget_transaction, optional: true

  belongs_to :stripe_revokation_event, foreign_key: :stripe_revokation_event_id, class_name: 'StripeEvent',
                                       optional: true
  enum access_status: { granted: 'granted', revoked: 'revoked' }, _prefix: :access_status
  scope :with_subcriptions, -> { where.not(stripe_subscription_id: nil) }
  validates :user_id, uniqueness: {
    scope: %i[learning_item_id learning_item_type access_status],
    conditions: -> { access_status_granted }
  }

  def session_start_date
    session&.startDate
  end

  def session_end_date
    session&.endDate
  end

  def program_presenter
    program&.yunoo_title
  end

  # TODO: store the result of this call in db for debug
  # {"status"=>"unable to invite user using this email"}
  def add_user_to_session_on_lms
    lms_client.add_user_to_session(
      session._id,
      ERB::Util.url_encode(user.lms_email)
    )
  end

  def add_user_to_group_on_lms
    lms_client.add_user_to_group(
      group._id,
      ERB::Util.url_encode(user.lms_email)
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
    when 'Group'
      add_user_to_group_on_lms
    when 'Session'
      add_user_to_session_on_lms
    end
  end

  def remove_from_learning_item
    case learning_item_type
    when 'Group'
      remove_user_from_group
    when 'Session'
      remove_user_from_session
    end
  end

  def remove_user_from_group
    lms_client.remove_user_from_group(
      group._id,
      ERB::Util.url_encode(user.email)
    )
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
