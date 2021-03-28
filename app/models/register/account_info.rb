module Register
  class AccountInfo
    include ActiveModel::Model
    attr_accessor :subdomain, :email, :name
    validates :subdomain, :name, presence: true, format: /\A[a-zA-Z0-9]+[a-zA-Z0-9-._]*[a-zA-Z0-9]+\z/
    validates :email, presence: true, format: Devise.email_regexp
  end
end
