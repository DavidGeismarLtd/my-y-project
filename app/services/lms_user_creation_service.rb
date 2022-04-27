class LmsUserCreationService < ApplicationService
  def initialize(user_id:, products:, locale:)
    @user = User.find(user_id)
    @products = products
    @sessions_from_products = sessions_from_products
    @groups_from_product = groups_from_products
    @groups = (find_all_group_automations + @groups_from_product).flatten.uniq
    @locale = locale
  end

  def call
    # if user is not first_time buyer
    return @user.add_to_groups_on_360(@groups) if @user.learning_360_id && @groups.present?

    @user.find_or_create_on_360(@locale, @groups)
  end

  private

  def learning_items_from_products
    @learning_items_from_products ||=
      GlobalID::Locator.locate_many @products.pluck(:learning_item_global_id)
  end

  def sessions_from_products
    @sessions_from_products ||=
      learning_items_from_products.select { |learning_item| learning_item.is_a?(Session) }
  end

  def groups_from_products
    @groups_from_products ||=
      learning_items_from_products.select { |learning_item| learning_item.is_a?(Group) }
  end

  def find_all_group_automations
    groups = []
    @sessions_from_products.each do |session|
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
