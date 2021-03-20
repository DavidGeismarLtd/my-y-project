class Account < ApplicationRecord
  include EditablePageSupport
  belongs_to :account_owner, foreign_key: :account_owner_id, class_name: 'Administrator', inverse_of: 'ownable_account', optional: true
  validates :subdomain, :name, presence: true, uniqueness: true
  has_many :plan_subscriptions, dependent: :nullify
  has_many :plans, through: :plan_subscriptions
  has_many :pages
  has_many :editable_fields, through: :pages
  has_many :users
  has_many :administrators
end
