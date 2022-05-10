class LmsUserCreationService < ApplicationService
  attr_accessor :user, :groups, :locale, :product_learning_items

  def initialize(user:, product_learning_items:, locale:)
    self.user = user
    self.product_learning_items = products
    self.groups = (find_all_group_automations + groups_from_products).flatten.uniq
    self.locale = locale
    super()
  end

  def call
    # if user is not first_time buyer
    return user.add_to_groups_on_360(groups) if user.learning_360_id && groups.present?

    user.find_or_create_on_360(locale, groups)
  end

  private

  def learning_items_from_products
    @learning_items_from_products ||=
      GlobalID::Locator.locate_many(
        products.pluck(:learning_item_global_id)
      )
  end

  def sessions_from_products
    @sessions_from_products ||=
      learning_items_from_products.select do |learning_item|
        learning_item.is_a?(Session)
      end
  end

  def groups_from_products
    @groups_from_products ||=
      learning_items_from_products.select do |learning_item|
        learning_item.is_a?(Group)
      end
  end

  def find_all_group_automations
    groups = []
    sessions_from_products.each do |session|
      groups << session.all_group_automations
    end
    groups.flatten.uniq
  end
end

# no group, user is added to the default_group
# groups, user is added to the groups and not the default group
# session or programs can be associated to groups in Yunoo
# a group can also be associated to a product
# in any case on user creation, user should be created in his group
