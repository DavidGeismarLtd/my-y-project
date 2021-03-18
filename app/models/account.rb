class Account < ApplicationRecord
  include EditablePageSupport
  validates :plan, :subdomain, :name, presence: true
  has_many :pages
  has_many :editable_fields, through: :pages
  has_many :users
  has_many :administrators
end
