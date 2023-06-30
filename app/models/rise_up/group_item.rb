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
