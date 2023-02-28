# == Schema Information
#
# Table name: testimonials
#
#  id                :bigint           not null, primary key
#  learner_full_name :string
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  account_id        :bigint           not null
#  human_id          :string
#
# Indexes
#
#  index_testimonials_on_account_id  (account_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Testimonial < ApplicationRecord
  include Tenantable
  # associations
  has_many :products, through: :products_testimonials
  has_one_attached :image, dependent: :detach

  # translations
  translates :content, type: :text, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }, ransack: false
  translates :learner_title, type: :string, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }, ransack: false
  # validations
  validates :human_id, presence: true
  validates_length_of :content, maximum: 220, allow_blank: false
  validates_length_of :learner_title, maximum: 50, allow_blank: false
end
