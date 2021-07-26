# frozen_string_literal: true

# administrator class
class Administrator < User
  MAX_PER_ACCOUNT = 3
  MAX_PER_ACCOUNT_TEST = 10
  validates_with AdminValidator
end
