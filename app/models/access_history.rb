# == Schema Information
#
# Table name: access_histories
#
#  id                        :bigint           not null, primary key
#  status                    :string           not null
#  created_at                :datetime         not null
#  updated_at                :datetime         not null
#  forced_revokation_link_id :bigint
#  registration_id           :bigint           not null
#  stripe_event_id           :bigint
#
# Indexes
#
#  index_access_histories_on_forced_revokation_link_id  (forced_revokation_link_id)
#  index_access_histories_on_registration_id            (registration_id)
#  index_access_histories_on_stripe_event_id            (stripe_event_id)
#
# Foreign Keys
#
#  fk_rails_...  (forced_revokation_link_id => forced_revokation_links.id)
#  fk_rails_...  (registration_id => registrations.id)
#  fk_rails_...  (stripe_event_id => stripe_events.id)
#
class AccessHistory < ApplicationRecord
  belongs_to :registration
  belongs_to :stripe_event, optional: true
end
