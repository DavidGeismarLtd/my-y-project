# == Schema Information
#
# Table name: rise_up_group_items
#
#  id         :bigint           not null, primary key
#  item_type  :string           not null
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  account_id :bigint           not null
#  group_id   :bigint           not null
#  item_id    :bigint           not null
#
# Indexes
#
#  index_rise_up_group_items_on_account_id  (account_id)
#  index_rise_up_group_items_on_group_id    (group_id)
#  index_rise_up_group_items_on_item        (item_type,item_id)
#
# Foreign Keys
#
#  fk_rails_...  (account_id => accounts.id)
#  fk_rails_...  (group_id => rise_up_groups.id)
#
module RiseUp
  class GroupItem < ApplicationRecord
    include Tenantable

    self.table_name = 'rise_up_group_items'

    belongs_to :group, class_name: 'RiseUp::Group'
    belongs_to :item, polymorphic: true

    def present_group_name
      group.name
    end
  end
end
