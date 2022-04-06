# == Schema Information
#
# Table name: groups
#
#  id         :bigint           not null, primary key
#  lms_data   :jsonb            not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#
# Indexes
#
#  index_groups_on_account_id  (account_id)
#  index_groups_on_lms_data    (lms_data) USING gin
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class Group < ApplicationRecord
  include SkillsSupport
  include Lms::Group
  acts_as_tenant(:account)
  belongs_to :account
  has_one :product, as: :learning_item, dependent: :destroy
  has_many :registrations, dependent: :destroy, as: :item
  store_accessor :lms_data, :name, :_id, :parent, :public

  def active_product
    @active_product ||= products.for_sale.last
  end

  def duration_in_hours
    0
  end

  def duration_in_minutes
    0
  end

  def author
    nil
  end

  def default_lms_image
    {}
  end
end
