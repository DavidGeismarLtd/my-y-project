# frozen_string_literal: true

# == Schema Information
#
# Table name: programs
#
#  id                               :bigint           not null, primary key
#  best_seller_tag                  :boolean
#  default_lms_image                :jsonb            not null
#  description                      :text
#  duration_in_hours                :integer          default(0)
#  duration_in_minutes              :integer          default(0)
#  header_video                     :string
#  lms_data                         :jsonb            not null
#  lms_title                        :string
#  only_show_in_available_languages :boolean          default(FALSE)
#  order                            :integer
#  publication_status               :string           default("draft")
#  session_subscription_mode        :string           default("unique")
#  upcoming_date                    :date
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint           not null
#  author_id                        :bigint
#
# Indexes
#
#  index_programs_on_account_id  (account_id)
#  index_programs_on_author_id   (author_id)
#  index_programs_on_lms_data    (lms_data) USING gin
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (author_id => authors.id)
#
class Program < ApplicationRecord
  DEFAULT_IMG_COVER = 'https://res.cloudinary.com/dockcyr0z/image/upload/scvqp7usqf1x02aahfs3711ticum.jpg'
  PUBLICATION_STATUS_ORDER = %i[published draft]

  include CacheSupport
  include MoneyRails::ActionViewExtension
  include ProgramSupport::ProductSupport
  include ProgramSupport::SeoSupport
  include ProgramSupport::AdminPresenters
  include ProgramSupport::SessionSupport
  include ProgramSupport::ProgramStatusSupport
  include Lms::Program

  default_scope { order(order: :asc) }

  acts_as_tenant(:account)
  store_accessor :lms_data, :name, :elements

  has_and_belongs_to_many :arguments

  has_one_attached :image_cover, dependent: :detach
  has_one_attached :og_image, dependent: :detach
  belongs_to :author, optional: true
  belongs_to :account

  # handles many to many recommandations
  has_many :recommendable_programs_recommended_programs, foreign_key: :recommendable_program_id
  has_many :recommended_programs, through: :recommendable_programs_recommended_programs
  has_many :products, as: :item, dependent: :destroy
  has_many :languages_programs
  has_many :languages, through: :languages_programs
  has_many :group_items, as: :item, dependent: :destroy
  has_many :groups, through: :group_items
  has_many :tickets, dependent: :nullify
  has_many :sessions, dependent: :destroy
  has_many :registrations, through: :sessions
  has_many :courses_programs, dependent: :destroy
  has_many :courses, through: :courses_programs
  has_many :programs_skills, dependent: :destroy
  has_many :visible_programs_skills, -> { visible }, class_name: 'ProgramsSkill'
  has_many :skills, through: :programs_skills
  has_many :languages_programs, dependent: :destroy
  has_many :languages, through: :languages_programs

  has_many :sessions_with_future_start_date, lambda {
    future_start_date.includes(%i[program arguments])
  }, class_name: 'Session'
  has_many :session_with_earliest_future_start_date, lambda {
    future_start_date.order("lms_data ->'startDate' ASC".arel_sql)
  }, class_name: 'Session'
  has_many :session_with_earliest_future_end_date, lambda {
    future_end_date.order("lms_data ->'endDate' ASC".arel_sql)
  }, class_name: 'Session'
  has_many :future_end_date_session_ordered_by_price_asc, lambda {
                                                            future_end_date.with_products_by_price_asc
                                                          }, class_name: 'Session'
  has_many :sessions_with_future_end_date, lambda {
    future_end_date.includes(%i[program arguments])
  }, class_name: 'Session'
  scope :visible, -> { where(publication_status: %w[published]) }
  scope :ordered_by_language, lambda { |lang|
                                left_outer_joins(languages_programs: :language).order(Arel.sql("languages.code = '#{lang}' DESC"))
                              }
  scope :order_by_publication_status, lambda {
    order(Arel.sql(PUBLICATION_STATUS_ORDER.map do |publication_status|
                     "publication_status='#{publication_status}' DESC"
                   end.join(', ')))
  }
  enum publication_status: { published: 'published', draft: 'draft' },
       _prefix: :publication_status
  enum session_subscription_mode: { unique: 'unique', selectable: 'selectable' },
       _prefix: :session_subscription_mode
  validates :publication_status, inclusion: { in: publication_statuses.keys }
  validates_with EmbeddedVideoValidator
  validate :limit_arguments
  validates :image_cover, content_type: %i[png jpg jpeg], size: {
    less_than: 1.megabytes,
    message: I18n.t('activerecord.errors.models.file_size_to_big')
  }

  translates :description, :goals, type: :text, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }
  translates :headline, :yunoo_title, :short_description, type: :string, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }

  # no fallback_proc
  translates :slug, type: :string
  extend FriendlyId

  friendly_id :yunoo_title_with_id, use: %i[scoped mobility], scope: :account_id

  with_options(on: %i[published]) do |published|
    published.validates_numericality_of :duration_in_hours, greater_than_or_equal_to: 0
    published.validates_numericality_of :duration_in_minutes, greater_than_or_equal_to: 0, less_than_or_equal_to: 60
    published.validates_length_of :headline, minimum: 5, maximum: 200, allow_blank: false
    published.validates_length_of :short_description, minimum: 5, maximum: 120, allow_blank: false
    published.validates_length_of :description, minimum: 5, maximum: 900, allow_blank: false
  end
  with_options(on: %i[published draft]) do |draft|
    draft.validates_length_of :yunoo_title, maximum: 56
    draft.validates_length_of :headline, maximum: 255
  end
  with_options(on: %i[import draft published]) do |at_import|
    at_import.validates :yunoo_title, :author, presence: true
  end

  def active_product
    @active_product ||= products.for_sale.last
  end

  def limit_arguments
    if arguments.count > 3
      errors.add(
        :max_arguments_limit,
        'Vous ne pouvez pas avoir plus de 3 arguments de vente'
      )
    end
  end

  def self.published_available_languages_cached(tenant)
    data = Rails.cache.fetch(default_cache_key) if tenant
    if data.blank?
      data = Language.in_published_programs(tenant)
      Rails.cache.write(default_cache_key, data) if tenant
    end

    data
  end

  def yunoo_title_with_id
    "#{yunoo_title} #{id}"
  end

  def categories_for_gtm
    visible_programs_skills.map do |program_skill|
      program_skill.skill.yunoo_name
    end.join(', ')
  end

  private

  def should_generate_new_friendly_id?
    return true if slug.blank?

    yunoo_title_changed? || super
  end
end
