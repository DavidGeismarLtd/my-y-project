class Form < ApplicationRecord
  include Tenantable
  validates :name, presence: true, uniqueness: { scope: :account_id }
end