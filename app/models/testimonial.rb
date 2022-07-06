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
  has_many :products, through: :products_testimonials
  acts_as_tenant(:account)
  belongs_to :account
  has_one_attached :image, dependent: :detach
  translates :content, type: :text, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }
  translates :learner_title, type: :string, fallback_proc: proc {
    ActsAsTenant.current_tenant&.default_locale&.to_sym
  }
  validates :human_id, presence: true
  validates_length_of :content, minimum: 5, maximum: 196, allow_blank: false
  validates_length_of :learner_title, minimum: 5, maximum: 50, allow_blank: false
end
