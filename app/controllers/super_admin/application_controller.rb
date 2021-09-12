# frozen_string_literal: true

# application controller
module SuperAdmin
  class ApplicationController < ActionController::Base
    layout 'platform_admin'
    include Pundit
  end
end
