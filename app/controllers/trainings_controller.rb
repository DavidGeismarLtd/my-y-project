class TrainingsController < ApplicationController
  def index
    @category = Category.find_by(name: trainings_params[:cat])
    @category ||= NullCategory.new
  end

  def show
    @training = Training.find(training_params[:id])
  end

  private

  def trainings_params
    params.permit(:cat)
  end

  def training_params
    params.permit(:id)
  end
end
