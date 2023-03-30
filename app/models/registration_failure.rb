# == Schema Information
#
# Table name: app_options
#
#  id             :bigint           not null, primary key
#  name           :string
#  price_cents    :integer          default(0), not null
#  price_currency :string           default("EUR"), not null
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
class RegistrationFailure < ApplicationRecord
  belongs_to :registration
end
