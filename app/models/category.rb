class Category < ApplicationRecord
  acts_as_tenant(:account)
  has_many :programs
  belongs_to :account
  validates :name, :description, presence: true
  validates :name, uniqueness: true

  alias_attribute :label, :name

  def method_missing(method_name)
    return true if "#{name}?" == method_name.to_s

    false if method_name.to_s[-1] == '?'
  end
end
