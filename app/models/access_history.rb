# == Schema Information
#
# Table name: access_histories
#
#  id              :bigint           not null, primary key
#  status          :string           not null
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  registration_id :bigint           not null
#
# Indexes
#
#  index_access_histories_on_registration_id  (registration_id)
#
# Foreign Keys
#
#  fk_rails_...  (registration_id => registrations.id)
#
class AccessHistory < ApplicationRecord
  belongs_to :registration
  belongs_to :stripe_event
end
