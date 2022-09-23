# frozen_string_literal: true

# == Schema Information
#
# Table name: arguments
#
#  id          :bigint           not null, primary key
#  description :string
#  icon        :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  account_id  :bigint           not null
#
# Indexes
#
#  index_arguments_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Argument < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  validates :description, presence: true
  translates :description, type: :string, fallback_proc: proc { ActsAsTenant&.current_tenant&.default_locale&.to_sym }
  localy_validates(
    :description,
    presence: true,
    length: 5..40,
    allow_blank: false
  )
end
