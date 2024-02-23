# == Schema Information
#
# Table name: three_sixty_learning_custom_fields
#
#  id         :bigint           not null, primary key
#  lifecycle  :string           default("live")
#  lms_data   :jsonb            not null
#  lms_name   :string
#  account_id :bigint           not null
#  lms_id     :string
#
# Indexes
#
#  index_360_custom_fields_on_lms_id_and_account_id                 (lms_id,account_id) UNIQUE
#  index_three_sixty_learning_custom_fields_on_account_id           (account_id)
#  index_three_sixty_learning_custom_fields_on_name_and_account_id  (lms_name,account_id) UNIQUE
#
module ThreeSixtyLearning
  class CustomField < ApplicationRecord
    include LearningItemSupport
    include Lms::ThreeSixtyLearning::CustomField
    validates :lms_name, uniqueness: { scope: :account_id }
  end
end
