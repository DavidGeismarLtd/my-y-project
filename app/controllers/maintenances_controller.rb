class MaintenancesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show]
  layout false

  def show; end
end
