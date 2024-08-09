module BillableSupport
  extend ActiveSupport::Concern

  included do
    has_one :billing_detail, dependent: :destroy, as: :billable
  end
end
