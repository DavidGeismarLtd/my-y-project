module AssociatedGroupsSupport
  extend ActiveSupport::Concern
  included do
    has_many :group_items, as: :item, dependent: :destroy
    has_many :groups, through: :group_items
  end
end
