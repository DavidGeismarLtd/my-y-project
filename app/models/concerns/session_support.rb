module SessionSupport
  extend ActiveSupport::Concern
  include Argumentable
  include DatetimeScopeSupport
  included do
    acts_as_tenant(:account)
    belongs_to :account
    has_many :products, dependent: :destroy, as: :learning_item
    has_many :registrations, as: :learning_item, dependent: :destroy
    store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit, :name
    # max 200 caracteres
    translates :details, type: :text
    localy_validates(
      :details,
      length: { minimum: 5, maximum: 200 },
      allow_blank: true
    )
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
  end

  def sessionable?
    false
  end

  def available_seats_count
    nil
  end

  def categories_for_gtm
    ''
  end
end
