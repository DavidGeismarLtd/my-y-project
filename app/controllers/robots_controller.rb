class RobotsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    @account = current_tenant
    respond_to do |format|
      format.text
    end
  end
end
