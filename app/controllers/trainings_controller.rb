class TrainingsController < ApplicationController
  def index
    @category = Category.find_by(name: trainings_params[:cat])
    @category ||= NullCategory.new
  end

  private

  def trainings_params
    params.permit(:cat)
  end
end
