# frozen_string_literal: true

# administrator class
class Administrator < User
  MAX_PER_ACCOUNT = 3
  MAX_PER_ACCOUNT_TEST = 10
  # account owner account has administrator account on it
  has_one :ownable_account, class_name: 'Account', foreign_key: :account_owner_id, inverse_of: 'account_owner'

  validates_with AdminValidator
end
