# frozen_string_literal: true

# application controller
class SuperAdmin
  class ApplicationController < ActionController::Base
    layout 'platform_admin'
    before_action :masquerade!
    before_action :authenticate_super_admin!
  end
end
