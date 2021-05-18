class GroupItem < ApplicationRecord
  acts_as_tenant(:account)
  belongs_to :account
  belongs_to :group
  belongs_to :item, polymorphic: true

  def present_group_name
    group.name
  end
end
