# frozen_string_literal: true

module Constraint
  # checkin if account has site option
  class IsAccountWithSite
    def matches?(request)
      account = Account.find_by(
        domain: request.domain,
        subdomain: request.subdomain
      )

      return false unless account

      account.has_active_site?
    end
  end
end
