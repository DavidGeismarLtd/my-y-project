# frozen_string_literal: true

module Constraint
  # checkin if account has site option
  class IsAccountWithSite
    def matches?(request)
      account = if request.domain != ENV['APP_DOMAIN']
                  Account.find_by(
                    domain: request.domain,
                    subdomain: request.subdomain
                  )
                else
                  Account.find_by(subdomain: request.subdomain)
                end
      return false unless account

      account.has_active_site?
    end
  end
end
