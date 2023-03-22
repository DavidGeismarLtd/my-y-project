module AssociatedGroupsSupport
  extend ActiveSupport::Concern
  included do
    has_many :three_sixty_learning_group_items, as: :item, dependent: :destroy,
                                                class_name: 'ThreeSixtyLearning::GroupItem'
    has_many :three_sixty_learning_groups, through: :three_sixty_learning_group_items, source: :group
    has_many :rise_up_group_items, as: :item, dependent: :destroy, class_name: 'ThreeSixtyLearning::GroupItem'
    has_many :rise_up_groups, through: :rise_up_group_items, source: :group
  end
end
