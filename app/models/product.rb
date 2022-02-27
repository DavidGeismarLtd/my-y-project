# == Schema Information
#
# Table name: products
#
#  id                               :bigint           not null, primary key
#  deprecated                       :boolean          default(FALSE)
#  free                             :boolean          default(FALSE)
#  item_type                        :string
#  price_cents                      :integer          default(0), not null
#  publication_status               :string           default("draft")
#  user_deactivation_period_in_days :integer
#  created_at                       :datetime         not null
#  updated_at                       :datetime         not null
#  account_id                       :bigint
#  item_id                          :integer
#
# Indexes
#
#  index_products_on_account_id  (account_id)
#
class Product < ApplicationRecord
  include CacheSupport
  include PublishableSupport
  after_create :deprecate_predecessors
  monetize :price_cents
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :item, polymorphic: true
  has_one :self_ref, class_name: 'Product', foreign_key: :id
  has_one :program, through: :self_ref, source: :item, source_type: 'Program'
  has_one :session, through: :self_ref, source: :item, source_type: 'Session'
  has_one :group, through: :self_ref, source: :item, source_type: 'Group'
  has_many :languages_products
  has_many :languages, through: :languages_products

  scope :with_session, -> { where(item_type: 'Session') }
  scope :with_group, -> { where(item_type: 'Session') }
  scope :with_program, -> { where(item_type: 'Program') }
  scope :with_session_future, lambda {
                                joins(:session).with_session.where('(sessions.lms_data::jsonb->> ?) > ?', 'endDate', Time.now)
                              }
  scope :with_session_subscription_mode_unique_program_and_future_end_date_sessions, lambda {
                                                                                       joins(program: :sessions).where('(sessions.lms_data::jsonb->> ?) > ?', 'endDate', Time.now).where('program.session_subscription_mode' => %w[unique])
                                                                                     }
  scope :for_sale, -> { where(deprecated: false) }
  scope :with_session_future_or_unique_program_with_future_sessions, lambda {
                                                                       with_session_future + with_session_subscription_mode_unique_program_and_future_end_date_sessions
                                                                     }
  scope :ordered_by_language, lambda { |lang|
                                left_outer_joins(languages_products: :language).order(Arel.sql("languages.code = '#{lang}' DESC"))
                              }

  def deprecate_predecessors
    Product
      .where.not(id: id)
      .where(
        item_type: item.class.to_s,
        item_id: item.id
      )
      .update_all(
        deprecated: true
      )
  end

  def categories_for_gtm
    item.categories_for_gtm
  end

  def associated_session
    return item if item.is_a?(Session)

    return item.open_for_registrations_session if item.is_a?(Program) && item.session_subscription_mode_unique?
  end

  def self.published_available_languages_cached(tenant)
    data = Rails.cache.fetch(default_cache_key) if tenant
    if data.blank?
      data = Language.in_published_products(tenant)
      Rails.cache.write(default_cache_key, data) if tenant
    end

    data
  end
end
