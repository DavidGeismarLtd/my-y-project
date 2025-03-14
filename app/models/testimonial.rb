# == Schema Information
#
# Table name: testimonials
#
#  id                :bigint           not null, primary key
#  identifier        :string           not null
#  learner_full_name :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#
# Indexes
#
#  index_testimonials_on_account_id                 (account_id)
#  index_testimonials_on_identifier_and_account_id  (identifier,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Testimonial < ApplicationRecord
  include IdentifierSupport
  include Tenantable
  # associations
  has_many :products_testimonials, dependent: :destroy
  has_many :products, through: :products_testimonials
  has_one_attached :image, dependent: :detach

  # translations
  translates :content, type: :text, ransack: false
  translates :learner_title, type: :string, ransack: false
  # validations
  validates_length_of :content, maximum: 220, allow_blank: false
  validates_length_of :learner_title, maximum: 50, allow_blank: false

  def maglev_label
    identifier
  end

  def maglev_image
    image.attached? ? Rails.application.routes.url_helpers.rails_blob_url(image, only_path: true) : nil
  end

  def self.maglev_fetch_testimonials(site:, keyword:, max_items:)
    Mobility.with_locale(ActsAsTenant.current_tenant.default_language_code) do
      ActsAsTenant.current_tenant.testimonials.i18n do
        content.matches("%#{keyword}%")
      end.limit(max_items)
    end
  end
end
