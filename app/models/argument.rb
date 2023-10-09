# frozen_string_literal: true

# == Schema Information
#
# Table name: arguments
#
#  id         :bigint           not null, primary key
#  identifier :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_arguments_on_account_id                 (account_id)
#  index_arguments_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Argument < ApplicationRecord
  include Tenantable
  include IdentifierSupport
  translates :description, type: :string, ransack: false
  validates :description, presence: true, length: { minimum: 2, maximum: 40 }
end
