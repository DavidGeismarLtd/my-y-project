# == Schema Information
#
# Table name: three_sixty_learning_group_items
#
#  id         :bigint           not null, primary key
#  item_type  :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  group_id   :bigint           not null
#  item_id    :integer          not null
#
# Indexes
#
#  index_three_sixty_learning_group_items_on_account_id  (account_id)
#  index_three_sixty_learning_group_items_on_group_id    (group_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (group_id => three_sixty_learning_groups.id)
#
module ThreeSixtyLearning
  class GroupItem < ApplicationRecord
    include Tenantable

    belongs_to :group, class_name: 'ThreeSixtyLearning::Group'
    belongs_to :item, polymorphic: true

    def present_group_name
      group.name
    end
  end
end
