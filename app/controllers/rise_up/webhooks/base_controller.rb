module RiseUp
  module Webhooks
    class BaseController < ApplicationController
      include Tenantable
      include TenantSetter
      skip_before_action :authenticate_user!
      skip_before_action :verify_authenticity_token
    end
  end
end