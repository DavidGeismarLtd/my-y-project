class FindGroupAutomationsService < ApplicationService
  attr_accessor :learning_items

  def initialize(learning_items)
    self.learning_items = learning_items
    super()
  end

  def call
    groups = []
    learning_items.each do |learning_item|
      case learning_item.class.to_s
      when 'Group'
        groups.push(learning_item)
      when 'Session'
        groups.push(learning_item.all_group_automations)
      end
    end
    groups.flatten.uniq
  end

  # def learning_items
  #   @learning_items ||= GlobalID::Locator.locate_many @learning_item_global_ids
  # end
end
