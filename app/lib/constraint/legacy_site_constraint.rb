module Constraint
  class LegacySiteConstraint
    def matches?(request)
      account = Account.find_by(domain: request.domain, subdomain: request.subdomain)
      account&.maglev_site.nil?
    end
  end
end
