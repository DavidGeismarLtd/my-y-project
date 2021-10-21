# frozen_string_literal: true

# Author class
class BillingDetail < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
end
