module BillableSupport
  extend ActiveSupport::Concern

  included do
    has_one :billing_detail, dependent: :destroy, as: :billable
    after_create :set_billing_detail
  end
end
