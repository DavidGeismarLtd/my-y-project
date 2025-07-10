module Register
  class AccountInfo
    include ActiveModel::Model
    attr_accessor :subdomain, :email, :name
    # Each subdomain part must have a length no greater than 63.
    # Each subdomain part must begin and end with an alpha-numeric (i.e. letters [A-Za-z] or digits [0-9]).
    # Each subdomain part may contain hyphens (dashes), but may not begin or end with a hyphen.
    validates :name, presence: true
    validates :subdomain, presence: true, format: /\A[a-z0-9](?:[a-z0-9\-]{0,61}[a-z0-9])?\z/
    validate :subdomain_available
    validates :email, presence: true, format: Devise.email_regexp

    private

    def subdomain_available
      errors.add(:subdomain, :already_taken) if Account.find_by(subdomain: subdomain)
    end
  end
end
