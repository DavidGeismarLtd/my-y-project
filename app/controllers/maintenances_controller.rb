class MaintenancesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show]
  layout 'maintenance'

  def show; end
end
