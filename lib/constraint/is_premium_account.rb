# frozen_string_literal: true

module Constraint
  # checkin if account is premium
  class IsPremiumAccount
    def matches?(request)
      account = Account.find_by(subdomain: request.subdomain)
      return false unless account

      account.is_premium?
    end
  end
end
