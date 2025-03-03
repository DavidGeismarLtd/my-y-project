# == Schema Information
#
# Table name: rise_up_partners
#
#  id         :bigint           not null, primary key
#  color      :string
#  lifecycle  :string           default("live")
#  lms_data   :jsonb
#  lms_name   :string
#  slug       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_rise_up_partners_on_account_id             (account_id)
#  index_rise_up_partners_on_lms_id_and_account_id  (lms_id,account_id) UNIQUE
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#
class RiseUp::Partner < ApplicationRecord
  include Lms::LearningItemSupport
  include Lms::RiseUp::Partner
  store_accessor :lms_data, :name, :img
  has_many :partners_trainings, class_name: 'RiseUp::PartnersTraining', foreign_key: 'partner_id'
  has_many :trainings, through: :partners_trainings, class_name: 'RiseUp::Training', foreign_key: 'partner_id'
  has_many :partners_training_paths, class_name: 'RiseUp::PartnersTrainingPath', foreign_key: 'partner_id'
  has_many :training_paths, through: :partners_training_paths, class_name: 'RiseUp::TrainingPath', foreign_key: 'partner_id'


  def to_param
    # the expression (id && id.to_s) is the original active record implementation
    ::FriendlyId::Disabler.disabled? ? id&.to_s : super
  end
end
