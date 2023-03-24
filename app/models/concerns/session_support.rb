module SessionSupport
  extend ActiveSupport::Concern
  include Argumentable
  include DatetimeScopeSupport
  include ActionView::Helpers::DateHelper

  included do
    acts_as_tenant(:account)
    belongs_to :account
    has_many :products, dependent: :destroy, as: :learning_item
    has_many :registrations, as: :learning_item, dependent: :destroy
    store_accessor :lms_data, :_id, :startDate, :endDate, :hasUserLimit, :userLimit, :name, :sessionName, :sessionId
    # max 200 caracteres
    translates :details, type: :text
    localy_validates(
      :details,
      length: { minimum: 5, maximum: 200 },
      allow_blank: true
    )
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    scope :available_seats, -> { where(fully_booked: false) }
    scope :fully_booked, -> { where(fully_booked: true) }
  end

  def sessionable
    return program if is_a?(ThreeSixtyLearning::Session)

    return path if is_a?(ThreeSixtyLearning::PathSession)

    return training if is_a?(RiseUp::Session) || is_a?(RiseUp::SessionGroup)
  end

  def short_yunoo_title
    if sessionable
      <<~SHORT_YUNOO_TITLE
        #{I18n.t("activerecord.models.#{self.class.to_s.underscore}.one")} \
        - #{sessionable.lms_name.truncate(50)} - #{lms_name.truncate(50)} \
        - #{dates_presenter}
      SHORT_YUNOO_TITLE
    else
      <<~SHORT_YUNOO_TITLE
        #{I18n.t("activerecord.models.#{self.class.to_s.underscore}.one")} \
        - #{lms_name.truncate(50)} \
        - #{dates_presenter}
      SHORT_YUNOO_TITLE
    end
  end

  def yunoo_title
    if sessionable
      <<~YUNOO_TITLE
        #{I18n.t("activerecord.models.#{self.class.to_s.underscore}.one")} \
        - #{sessionable.lms_name} - #{lms_name} \
        #{dates_presenter}
      YUNOO_TITLE
    else
      <<~YUNOO_TITLE
        #{I18n.t("activerecord.models.#{self.class.to_s.underscore}.one")} \
        - #{lms_name} \
        #{dates_presenter}
      YUNOO_TITLE
    end
  end

  def dates_presenter
    if start_date && end_date
      "- #{I18n.l(start_date, format: :short)} - #{I18n.l(end_date, format: :short)}"
    elsif start_date
      "- #{I18n.t('views.sessions.starting_from')} #{I18n.l(start_date, format: :short)}"
    end
  end

  def sessionable?
    false
  end

  # def available_seats_count
  #   nil
  # end
end
