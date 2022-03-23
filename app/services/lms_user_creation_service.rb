class LmsUserCreationService < ApplicationService
  def initialize(user_id:, session_ids:, group_ids:, locale:)
    @user = User.find(user_id)
    @sessions = Session.where(id: session_ids.split(','))
    @groups_from_product = Group.where(id: group_ids.split(','))
    @groups = (find_all_group_automations + @groups_from_product).flatten.uniq
    @locale = locale
  end

  def call
    # if user is not first_time buyer
    return @user.add_to_groups_on_360(@groups) if @user.learning_360_id && @groups.present?

    @user.find_or_create_on_360(@locale, @groups)
  end

  private

  def find_all_group_automations
    groups = []
    @sessions.each do |session|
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
