module AssociatedGroupsSupport
  extend ActiveSupport::Concern
  included do
    has_many :three_sixty_learning_group_items, as: :item, dependent: :destroy,
                                                class_name: 'ThreeSixtyLearning::GroupItem'
    has_many :three_sixty_learning_groups, through: :three_sixty_learning_group_items, source: :group,
                                           class_name: 'ThreeSixtyLearning::Group'
    has_many :rise_up_group_items, as: :item, dependent: :destroy, class_name: 'RiseUp::GroupItem'
    has_many :rise_up_groups, through: :rise_up_group_items, source: :group, class_name: 'RiseUp::Group'
  end

  def group_items
    case account.lms_type
    when 'three_sixty_learning'
      three_sixty_learning_group_items
    when 'rise_up'
      rise_up_group_items
    end
  end

  def groups
    case account.lms_type
    when 'three_sixty_learning'
      three_sixty_learning_groups
    when 'rise_up'
      rise_up_groups
    end
  end
end
