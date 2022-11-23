module SessionableSupport
  extend ActiveSupport::Concern
  include SkillsSupport
  include Tenantable
  included do
    has_many :sessions, dependent: :destroy, class_name: self::SESSION_CLASS
    has_many :registrations, through: :sessions
    validates :lms_id, presence: true, uniqueness: { scope: :account_id }
    belongs_to :author, optional: true
    has_many :products, as: :learning_item, dependent: :destroy
    has_many :available_sessions, lambda {
      future_end_date.available_seats
    }, class_name: self::SESSION_CLASS

    has_many :future_end_date_sessions, lambda {
      future_end_date
    }, class_name: self::SESSION_CLASS
  end
  # means this learning_item responds to
  # the sessions interface
  def sessionable?
    true
  end

  # to change
  def yunoo_title
    lms_name
  end

  def categories_for_gtm
    visible_learning_items_skills.map do |learning_item_skill|
      learning_item_skill.skill.yunoo_name
    end.join(', ')
  end
end
