class Page < ApplicationRecord
  acts_as_tenant(:account)
  has_many :editable_fields, dependent: :destroy
  belongs_to :account
  validates :name, uniqueness: { scope: :account_id }
end
