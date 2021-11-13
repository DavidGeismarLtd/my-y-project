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
#  fk_rails_...  (group_id => groups.id)
#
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
