class BusinessManagerLearningItem < ApplicationRecord
  belongs_to :business_manager
  belongs_to :learning_item, polymorphic: true
end
