module IdentifierSupport
  extend ActiveSupport::Concern
  included do
    validates :identifier, presence: true
    validates :identifier, uniqueness: { scope: :account_id }
  end
end
