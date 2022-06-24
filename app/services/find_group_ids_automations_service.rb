class FindGroupIdsAutomationsService < ApplicationService
  def initialize(learning_item_global_ids: [])
    @learning_item_global_ids = learning_item_global_ids
  end

  def call
    groups = []
    learning_items.each do |learning_item|
      case learning_item.class
      when Group
        groups.push(learning_item)
      when Session
        groups.push(learning_item.all_group_automations)
      end
    end

    groups.flatten.uniq.pluck(:id)
  end

  def learning_items
    @learning_items ||= GlobalID::Locator.locate_many @learning_item_global_ids
  end
end
