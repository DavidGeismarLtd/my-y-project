# All Administrate controllers inherit from this
# `Administrate::ApplicationController`, making it the ideal place to put
# authentication logic or other before_actions.
#
# If you want to add pagination or other controller-level concerns,
# you're free to overwrite the RESTful controller actions.
module Admin
  class UnauthorizedPlanError < StandardError; end
  # admin application controller
  class ApplicationController < Administrate::ApplicationController
    before_action :authenticate_super_admin
  end
end
