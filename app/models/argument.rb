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
  include Tenantable
  translates :description, type: :string, fallback_proc: proc {
                                                           ActsAsTenant&.current_tenant&.default_locale&.to_sym
                                                         }, ransack: false
  localy_validates(
    :description,
    presence: true,
    length: 5..40,
    allow_blank: false
  )
end
