class ApiController < ApplicationController
  skip_before_action :authenticate_user!
  protect_from_forgery unless: -> { request.format.json? }
end
