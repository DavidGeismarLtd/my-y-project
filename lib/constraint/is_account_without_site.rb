# frozen_string_literal: true

module Constraint
  # checkin if account has site option
  class IsAccountWithoutSite
    def matches?(request)
      account = Account.find_by(
        domain: request.domain,
        subdomain: subdomain(request)
      )

      return false unless account

      !account.has_active_site?
    end

    def subdomain(request)
      request.subdomain.present? ? request.subdomain : nil
    end
  end
end
