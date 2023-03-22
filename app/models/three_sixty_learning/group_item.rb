# == Schema Information
#
# Table name: group_items
#
#  id         :bigint           not null, primary key
#  item_type  :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  group_id   :bigint           not null
#  item_id    :integer
#
# Indexes
#
#  index_group_items_on_account_id  (account_id)
#  index_group_items_on_group_id    (group_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (group_id => three_sixty_learning_groups.id)
#
module ThreeSixtyLearning
  class GroupItem < ApplicationRecord
    include LearningItemSupport
    include Tenantable

    self.table_name = 'group_items'

    belongs_to :group, class_name: 'ThreeSixtyLearning::Group'
    belongs_to :item, polymorphic: true

    def present_group_name
      group.name
    end
  end
end
