# frozen_string_literal: true

# account_owner class
class AccountOwner < User
  has_one :ownable_account, class_name: 'Account', foreign_key: :account_owner_id, inverse_of: 'account_owner'
end
