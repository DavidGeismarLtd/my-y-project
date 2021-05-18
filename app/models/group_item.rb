class GroupItem < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :group
  belongs_to :item, polymorphic: true

  # temporary
  validate :single_group_by_item

  def single_group_by_item
    if GroupItem.find_by(item: item, group: group)
      errors.add(
        :single_group_by_item,
        'You can only add users to one group per program or session'
      )
    end
  end

  def present_group_name
    group.name
  end
end
