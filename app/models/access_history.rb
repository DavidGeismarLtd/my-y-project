# == Schema Information
#
# Table name: access_histories
#
#  id                        :bigint           not null, primary key
#  rationale                 :string           not null
#  status                    :string           not null
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  account_id                :bigint           not null
#  forced_revocation_link_id :bigint
#  registration_id           :bigint           not null
#  stripe_event_id           :bigint
#
# Indexes
#
#  index_access_histories_on_account_id                 (account_id)
#  index_access_histories_on_forced_revocation_link_id  (forced_revocation_link_id)
#  index_access_histories_on_registration_id            (registration_id)
#  index_access_histories_on_stripe_event_id            (stripe_event_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (forced_revocation_link_id => forced_revocation_links.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (stripe_event_id => stripe_events.id)
#
class AccessHistory < ApplicationRecord
  include Tenantable

  RATIONALES_LIST = %w[
    credit_expiration 
    credit_swap 
    item_purchased 
    learner_assigned_by_organization 
    subscription_paused 
    subscription_canceled 
    willfull_revocation 
    registration_request_approved 
    rise_up_waiting_list_registration
    deleted_on_rise_up
    archived_on_rise_up
    canceled_on_rise_up
    refused_on_rise_up
    validated_on_rise_up
  ].freeze

  belongs_to :registration
  belongs_to :stripe_event, optional: true
  # belongs_to paystack_event?
  belongs_to :forced_revocation_link, optional: true
  # validate status values
  validates :status, presence: true, inclusion: { in: %w[granted revoked refused canceled archived] }
  # validate rationale values
  validates :rationale, presence: true,
                        inclusion: { in: RATIONALES_LIST }
  enum status: { 
    granted: 'granted', 
    revoked: 'revoked', 
    refused: 'refused', 
    canceled: 'canceled', 
    archived: 'archived',
    validated: 'validated'
  }, _prefix: :status
  # others might include purchase_successfull, subscription_paused, subscription_resumed, subscription_canceled, subscription_expired
  enum rationale: {
    credit_expiration: 'credit_expiration',
    credit_swap: 'credit_swap',
    item_purchased: 'item_purchased',
    learner_assigned_by_organization: 'learner_assigned_by_organization',
    subscription_paused: 'subscription_paused',
    subscription_canceled: 'subscription_canceled',
    willfull_revocation: 'willfull_revocation',
    forced_revocation: 'forced_revocation',
    registration_request_approved: 'registration_request_approved',
    rise_up_waiting_list_registration: 'rise_up_waiting_list_registration',
    deleted_on_rise_up: 'deleted_on_rise_up',
    archived_on_rise_up: 'archived_on_rise_up',
    canceled_on_rise_up: 'canceled_on_rise_up',
    refused_on_rise_up: 'refused_on_rise_up',
  }

  present_select_options(:status)

  def revoked?
    status_revoked? || status_canceled? || status_archived?
  end
end
