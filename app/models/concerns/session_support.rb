module SessionSupport
  extend ActiveSupport::Concern
  include Argumentable
  include DatetimeScopeSupport
  included do
    acts_as_tenant(:account)
    belongs_to :account
    has_many :products, dependent: :destroy, as: :learning_item
    has_many :registrations, as: :learning_item, dependent: :destroy
    store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit, :name, :sessionName
    # max 200 caracteres
    translates :details, type: :text
    localy_validates(
      :details,
      length: { minimum: 5, maximum: 200 },
      allow_blank: true
    )
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
  end

  def sessionable
    return program if is_a?(Session)

    return path if is_a?(PathSession)
  end

  def yunoo_title
    <<~YUNOO_TITLE
      #{I18n.t('activerecord.models.session.one')} \
      - #{lms_name.first(100)} \
      - #{dates_presenter}
    YUNOO_TITLE
  end

  def short_yunoo_title
    <<~SHORT_YUNOO_TITLE
      #{I18n.t('activerecord.models.session.one')} \
      - #{lms_name} \
      - #{dates_presenter}
    SHORT_YUNOO_TITLE
  end

  def dates_presenter
    if start_date && end_date
      "#{start_date.strftime('%d/%m/%Y')} - #{end_date.strftime('%d/%m/%Y')}"
    elsif start_date
      "#{I18n.t('views.sessions.starting_from')} #{start_date.strftime('%d/%m/%Y')}"
    end
  end

  def sessionable?
    false
  end

  def categories_for_gtm
    ''
  end
end
