class LearningItemsController < ApplicationController
  layout 'learning_management_system/application'

  def index
    @learning_items = current_user.learning_items
  end
end
